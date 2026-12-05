[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidateSet('Prepare','Package')][string]$Phase,
    [Parameter(Mandatory)][string]$SourceRoot,
    [Parameter(Mandatory)][string]$OutputRoot,
    [Parameter(Mandatory)][ValidatePattern('^v[0-9]+\.[0-9]+\.[0-9]+$')][string]$Tag,
    [string]$PublisherSubject
)

$ErrorActionPreference = 'Stop'
$files = @('k8-kontakte-microsoft365.zip','k8-kontakte-outlook.xml')
$teamsEntries = @('manifest.json','color.png','outline.png','color32.png')
$allowedHosts = @(
    'developer.microsoft.com','funktion8.de','graph.microsoft.com',
    'schemas.microsoft.com','stgaldeskfunktion8api.z1.web.core.windows.net','www.w3.org'
)
$packages = Get-Content -Raw -LiteralPath (Join-Path $SourceRoot 'install.json') | ConvertFrom-Json
$team = @($packages.packages | Where-Object id -CEQ 'personal-app')
$outlook = @($packages.packages | Where-Object id -CEQ 'outlook-mail-add-in')
if ($packages.product -cne 'k8' -or $packages.packages.Count -ne 2 -or $team.Count -ne 1 -or $outlook.Count -ne 1 -or
    $team[0].file -cne "pakete/$($files[0])" -or $outlook[0].file -cne "pakete/$($files[1])" -or
    $Tag -cne "v$($team[0].version)") {
    throw 'Installationsmetadaten oder Release-Tag passen nicht zum k8-Paket.'
}

$payload = Join-Path $OutputRoot 'pakete'
$catalog = Join-Path $OutputRoot 'k8-kontakte.cat'
$byFileName = @{}
foreach ($package in $packages.packages) {
    $byFileName[[IO.Path]::GetFileName($package.file)] = $package
    $source = Join-Path $SourceRoot $package.file
    if ($package.sha256 -cnotmatch '^[a-f0-9]{64}$' -or (Get-FileHash -LiteralPath $source -Algorithm SHA256).Hash -ine $package.sha256) {
        throw 'Ein Microsoft-365-Paket entspricht nicht seiner veröffentlichten SHA-256-Prüfsumme.'
    }
}

function Assert-PublicManifest([string]$Manifest) {
    $urls = [regex]::Matches($Manifest, 'https?://(?<host>[A-Za-z0-9.-]+)')
    foreach ($match in $urls) {
        if ($match.Groups['host'].Value.ToLowerInvariant() -cnotin $allowedHosts) {
            throw 'Manifest enthält einen nicht vorgesehenen Host.'
        }
    }
}

function Read-ZipEntry($Entry) {
    $reader = [IO.StreamReader]::new($Entry.Open())
    try { $reader.ReadToEnd() } finally { $reader.Dispose() }
}

function Assert-Manifests {
    $zip = [IO.Compression.ZipFile]::OpenRead((Join-Path $SourceRoot $team[0].file))
    try {
        $names = @($zip.Entries | ForEach-Object FullName)
        if ($names.Count -ne $teamsEntries.Count -or (Compare-Object $teamsEntries $names -CaseSensitive)) {
            throw 'Das Teams-Paket enthält unerwartete Einträge.'
        }
        $text = Read-ZipEntry $zip.GetEntry('manifest.json')
        Assert-PublicManifest $text
        $manifest = $text | ConvertFrom-Json
        if ($manifest.id -cne $team[0].appId -or $manifest.version -cne $team[0].version -or
            $manifest.name.short -cne 'k8 Kontakte' -or $manifest.staticTabs[0].contentUrl -cne $team[0].entryPoint -or
            $manifest.webApplicationInfo.id -cne $packages.applications.frontend.applicationId) {
            throw 'Teams-Manifest und Installationsmetadaten stimmen nicht überein.'
        }
    } finally { $zip.Dispose() }

    $text = Get-Content -Raw -LiteralPath (Join-Path $SourceRoot $outlook[0].file)
    Assert-PublicManifest $text
    [xml]$manifest = $text
    if ($manifest.OfficeApp.Id -cne $outlook[0].appId -or $manifest.OfficeApp.Version -cne $outlook[0].version -or
        $manifest.OfficeApp.DisplayName.DefaultValue -cne 'k8 Kontakte' -or !$text.Contains($outlook[0].entryPoint)) {
        throw 'Outlook-Manifest und Installationsmetadaten stimmen nicht überein.'
    }
}

function Get-Sha256([string]$Path) {
    (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash.ToLowerInvariant()
}

function New-FileComponent([string]$Reference,[string]$Name,[string]$Hash) {
    [ordered]@{
        type = 'file'
        'bom-ref' = $Reference
        name = $Name
        hashes = @(@{alg='SHA-256';content=$Hash})
    }
}

Assert-Manifests
if ($Phase -ceq 'Prepare') {
    if (Test-Path -LiteralPath $OutputRoot) { throw 'Für jeden Build ist ein neues Ausgabeverzeichnis erforderlich.' }
    $null = New-Item -ItemType Directory -Path $payload
    foreach ($file in $files) {
        Copy-Item -LiteralPath (Join-Path $SourceRoot $byFileName[$file].file) -Destination (Join-Path $payload $file)
    }
    $null = New-FileCatalog -Path $payload -CatalogFilePath $catalog -CatalogVersion 2.0
    if ((Test-FileCatalog -Path $payload -CatalogFilePath $catalog).ToString() -cne 'Valid') {
        throw 'Der neue Katalog konnte nicht gegen beide Installationsdateien validiert werden.'
    }
    return
}

if ([string]::IsNullOrWhiteSpace($PublisherSubject)) { throw 'Der erwartete zertifizierte Herausgeber fehlt.' }
$signature = Get-AuthenticodeSignature -LiteralPath $catalog
if ($signature.Status -ne 'Valid' -or $signature.SignerCertificate.Subject -cne $PublisherSubject -or
    !$signature.TimeStamperCertificate) {
    throw 'Der Katalog braucht eine gültige Authenticode-Signatur des erwarteten Herausgebers samt Zeitstempel.'
}
$check = Test-FileCatalog -Path $payload -CatalogFilePath $catalog -Detailed
if ($check.Status -ne 'Valid' -or $check.HashAlgorithm -ne 'SHA256' -or
    (Compare-Object $files @($check.CatalogItems.Keys) -CaseSensitive)) {
    throw 'Der signierte Katalog deckt nicht genau die zwei erwarteten Installationsdateien ab.'
}
$components = @(foreach ($file in $files) {
    $path = Join-Path $payload $file
    if ((Get-Sha256 $path) -cne $byFileName[$file].sha256) { throw 'Signiertes Paket weicht vom geprüften Original ab.' }
    New-FileComponent "pakete/$file" "pakete/$file" (Get-Sha256 $path)
})
$components += New-FileComponent 'k8-kontakte.cat' 'k8-kontakte.cat' (Get-Sha256 $catalog)
$zip = [IO.Compression.ZipFile]::OpenRead((Join-Path $payload $files[0]))
try {
    foreach ($entry in $zip.Entries) {
        $stream = $entry.Open()
        try {
            $hash = (Get-FileHash -InputStream $stream -Algorithm SHA256).Hash.ToLowerInvariant()
            $name = "pakete/$($files[0])!/$($entry.FullName)"
            $components += New-FileComponent $name $name $hash
        } finally { $stream.Dispose() }
    }
} finally { $zip.Dispose() }

$assetName = "k8-kontakte-installation-$Tag.zip"
$asset = Join-Path $OutputRoot $assetName
$payloadPaths = @($files | ForEach-Object {Join-Path $payload $_})
$zip = [IO.Compression.ZipFile]::Open($asset,[IO.Compression.ZipArchiveMode]::Create)
try {
    for ($i=0; $i -lt $files.Count; $i++) {
        $null = [IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip,$payloadPaths[$i],"pakete/$($files[$i])")
    }
    $null = [IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip,$catalog,'k8-kontakte.cat')
} finally { $zip.Dispose() }

$sbom = [ordered]@{
    bomFormat = 'CycloneDX'
    specVersion = '1.6'
    serialNumber = "urn:uuid:$([guid]::NewGuid())"
    version = 1
    metadata = @{
        timestamp = [datetime]::UtcNow.ToString('o')
        component = (New-FileComponent $assetName $assetName (Get-Sha256 $asset))
    }
    components = $components
}
$sbom | ConvertTo-Json -Depth 12 | Set-Content -LiteralPath (Join-Path $OutputRoot 'k8-kontakte.cdx.json') -Encoding utf8NoBOM

