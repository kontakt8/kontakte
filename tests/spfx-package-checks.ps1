#Requires -Version 7.4
$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
$catalog=Get-Content (Join-Path $root 'spfx-install.json') -Raw|ConvertFrom-Json
if($catalog.kind -ne 'kontakt8.spfx-installation' -or $catalog.hosting -ne 'customer-sharepoint-spfx'){throw 'Falscher Installationsweg'}
$package=Join-Path $root 'pakete/firmenadressbuch.sppkg'
if((Get-FileHash $package -Algorithm SHA256).Hash -ine $catalog.package.sha256){throw 'Paketpruefsumme falsch'}
$zip=[IO.Compression.ZipFile]::OpenRead($package)
try{
 function ReadEntry($archive,$path){$entry=$archive.GetEntry($path);if(!$entry){throw "Eintrag fehlt: $path"};$reader=[IO.StreamReader]::new($entry.Open());try{$reader.ReadToEnd()}finally{$reader.Dispose()}}
 $manifest=ReadEntry $zip 'AppManifest.xml'
 if($manifest -notlike ('*'+$catalog.release.version+'*') -or $manifest -notlike ('*'+$catalog.solutionId+'*')){throw 'Falsche SPFx-Version oder Identitaet'}
 $entry=$zip.GetEntry('ClientSideAssets/TeamsSPFxApp.zip');if(!$entry){throw 'Teams-Paket fehlt'}
 $stream=[IO.MemoryStream]::new();$entryStream=$entry.Open();try{$entryStream.CopyTo($stream)}finally{$entryStream.Dispose()};$stream.Position=0
 $teams=[IO.Compression.ZipArchive]::new($stream,[IO.Compression.ZipArchiveMode]::Read)
 try{
  $raw=ReadEntry $teams 'manifest.json';$m=$raw|ConvertFrom-Json
  if($m.id -ne $catalog.teamsManifestId -or $m.version -ne (($catalog.release.version -split '\.')[0..2] -join '.')){throw 'Falsche Teams-Identitaet oder Version'}
  if($m.staticTabs[0].contentUrl -notlike '*{teamSiteDomain}*' -or $raw -like '*stgaldeskfunktion8api*'){throw 'Nicht mandantenneutrales Teamsmanifest'}
 }finally{$teams.Dispose();$stream.Dispose()}
}finally{$zip.Dispose()}
$scriptPath=Join-Path $root $catalog.setup.path
if((Get-FileHash $scriptPath -Algorithm SHA256).Hash -ine $catalog.setup.sha256){throw 'Setup-Pruefsumme falsch'}
$tokens=$null;$errors=$null
$null=[Management.Automation.Language.Parser]::ParseFile($scriptPath,[ref]$tokens,[ref]$errors)
if($errors.Count){throw 'Setup-Syntaxfehler'}
if((Get-Content $scriptPath -Raw) -match '\$frontend'){throw 'Veraltetes Azure-Frontend im SPFx-Setup'}
$upgrade=Get-Content (Join-Path $root 'client-upgrade.json') -Raw|ConvertFrom-Json
if($upgrade.cleanup.obsoleteApps.Count -ne 2 -or $upgrade.cleanup.keepSolutionId -ne $catalog.solutionId){throw 'Unvollstaendige Bereinigung'}
foreach($doc in @('README.md','SPFX-ADMIN.md','AUFRAEUMEN.md','UPGRADE.md','AGENTS.md')){if(!(Test-Path (Join-Path $root $doc))){throw "Anleitung fehlt: $doc"}}
Write-Output 'SPFx-Pruefung bestanden: Paket, Versionen, Identitaeten, Mandantenneutralitaet, Setup-Pruefsumme/Syntax und Bereinigungsablauf.'
