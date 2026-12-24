#Requires -Version 7.4
<#
.SYNOPSIS
Prueft oder ergaenzt die k8-Piloteinrichtung im eigenen Microsoft-365-Mandanten.
.DESCRIPTION
Ohne -Apply nur Bestandsaufnahme und Plan. Microsoft-Anmeldung und die Zustimmung
zu den angeforderten Verwaltungsberechtigungen sind davon unabhaengig.
Keine Kontaktinhalte, Kennwoerter oder Tokens werden protokolliert.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][guid]$TenantId,
    [Parameter(Mandatory)][ValidatePattern('^[^\s@]+@[^\s@]+$')][string]$AdminUpn,
    [Parameter(Mandatory)][ValidatePattern('^[^\s@]+@[^\s@]+$')][string]$EditorUpn,
    [switch]$Apply
)
$ErrorActionPreference = 'Stop'
$frontendId = '44cb7bcc-4372-4178-8fb0-ff11c9f09cb1'
$apiId = '90a1065f-11e3-455d-be51-b147bb3bc4d1'
$graphId = '00000003-0000-0000-c000-000000000000'
$exchangeId = '00000002-0000-0ff1-ce00-000000000000'
$scopeName = 'k8-Kontakte-v1-Mailkontakte'
$groupName = 'k8-Kontakte-v1-Dienst'
$ownerMarker = 'kontakt8/kontakte Initialize-K8Customer v1'
$roleSpecs = @(
    @{Name='k8-Kontakte-v1-Pflege'; Parent='Mail Recipients'; Commands=@{
        'Get-MailContact'=@('Identity','Filter','ResultSize');
        'Get-Contact'=@('Identity','ResultSize');
        'Set-Contact'=@('Identity','DisplayName','FirstName','LastName','Company','Department','Title','Phone','MobilePhone','StreetAddress','City','StateOrProvince','PostalCode','CountryOrRegion');
        'Set-MailContact'=@('Identity','ExternalEmailAddress');
        'Remove-MailContact'=@('Identity','Confirm')
    }},
    @{Name='k8-Kontakte-v1-Anlegen'; Parent='Mail Recipient Creation'; Commands=@{
        'New-MailContact'=@('Name','DisplayName','FirstName','LastName','ExternalEmailAddress')
    }},
    @{Name='k8-Kontakte-v1-Domaenen'; Parent='View-Only Configuration'; Commands=@{
        'Get-AcceptedDomain'=@()
    }}
)
function Graph([string]$Method,[string]$Path,$Body) {
    if ($Path -notlike '/v1.0/*') { throw 'Unerwarteter Graph-Pfad.' }
    $graphRequest = @{Method=$Method;Uri=('https://graph.microsoft.com'+$Path);OutputType='PSObject'}
    if ($null -ne $Body) { $graphRequest.Body=$Body|ConvertTo-Json -Depth 10; $graphRequest.ContentType='application/json' }
    Invoke-MgGraphRequest @graphRequest
}
function GraphRows([string]$Path) {
    do {
        $page=Graph GET $Path
        @($page.value) | Where-Object { $null -ne $_ }
        $next=[string]$page.'@odata.nextLink'
        if ($next -and !$next.StartsWith('https://graph.microsoft.com/v1.0/',[StringComparison]::Ordinal)) { throw 'Unerwartete Graph-Folgeseite.' }
        $Path=if($next){$next.Substring('https://graph.microsoft.com'.Length)}else{''}
    } while ($Path)
}
function FindSp([string]$AppId) {
    $rows=@(GraphRows ('/v1.0/servicePrincipals?$filter='+[uri]::EscapeDataString("appId eq '$AppId'")))
    if($rows.Count -gt 1){throw "Unternehmensanwendung nicht eindeutig: $AppId"}
    if($rows.Count){$rows[0]}
}
function EnsureSp([string]$AppId) {
    $sp=FindSp $AppId
    if(!$sp){$sp=Graph POST '/v1.0/servicePrincipals' @{appId=$AppId}}
    if($sp.appId -ine $AppId -or !$sp.accountEnabled){throw "Unternehmensanwendung fehlt oder ist gesperrt: $AppId"}
    $sp
}
function EnsureDelegated($Client,$Resource,[string]$Permission,[string]$UserId) {
    if(!@($Resource.oauth2PermissionScopes|Where-Object {$_.value -ceq $Permission -and $_.isEnabled}).Count){throw "Delegierte Berechtigung fehlt: $Permission"}
    $filter=[uri]::EscapeDataString("clientId eq '$($Client.id)' and resourceId eq '$($Resource.id)'")
    $grants=@(GraphRows ('/v1.0/oauth2PermissionGrants?$filter='+$filter))
    if(@($grants|Where-Object {$_.consentType -eq 'AllPrincipals' -and $Permission -cin ($_.scope -split ' ')}).Count){return}
    $own=@($grants|Where-Object {$_.consentType -eq 'Principal' -and $_.principalId -eq $UserId})
    if($own.Count -gt 1){throw 'Mehrdeutige Benutzerzustimmung. Keine Aenderung.'}
    if($own.Count){
        $scopes=@($own[0].scope -split ' '|Where-Object {$_})
        if($Permission -cnotin $scopes){$null=Graph PATCH ('/v1.0/oauth2PermissionGrants/'+$own[0].id) @{scope=((@($scopes)+$Permission|Sort-Object -Unique)-join ' ')}}
    }else{
        $null=Graph POST '/v1.0/oauth2PermissionGrants' @{clientId=$Client.id;resourceId=$Resource.id;consentType='Principal';principalId=$UserId;scope=$Permission}
    }
    $verified=@(GraphRows ('/v1.0/oauth2PermissionGrants?$filter='+$filter)|Where-Object {
        ($_.consentType -eq 'AllPrincipals' -or ($_.consentType -eq 'Principal' -and $_.principalId -eq $UserId)) -and $Permission -cin ($_.scope -split ' ')
    })
    if(!$verified.Count){throw "Zustimmung nicht zurueckgelesen: $Permission"}
}
function EnsureRole($Resource,[string]$PrincipalId,[string]$RoleId) {
    $path='/v1.0/servicePrincipals/'+$Resource.id+'/appRoleAssignedTo'
    if(!@(GraphRows $path|Where-Object {$_.principalId -eq $PrincipalId -and $_.appRoleId -eq $RoleId}).Count){
        $null=Graph POST $path @{principalId=$PrincipalId;resourceId=$Resource.id;appRoleId=$RoleId}
    }
    if(!@(GraphRows $path|Where-Object {$_.principalId -eq $PrincipalId -and $_.appRoleId -eq $RoleId}).Count){throw 'App-Rolle nicht zurueckgelesen.'}
}
function CheckRole($Spec) {
    $entries=@(Get-ManagementRoleEntry -Identity ($Spec.Name+'\*'))
    $expected=@($Spec.Commands.Keys|Sort-Object)
    if((@($entries.Name|Sort-Object)-join '|') -cne ($expected-join '|')){throw "Exchange-Rolle weicht vom k8-Plan ab: $($Spec.Name). Keine automatische Ueberschreibung."}
    foreach($entry in $entries){
        $parent=Get-ManagementRoleEntry -Identity ($Spec.Parent+'\'+$entry.Name)
        $wanted=@($Spec.Commands[$entry.Name]|Where-Object {$_ -in $parent.Parameters}|Sort-Object)
        if((@($entry.Parameters|Sort-Object)-join '|') -cne ($wanted-join '|')){throw "Exchange-Rollenparameter weichen ab: $($Spec.Name)/$($entry.Name)."}
    }
}
function CheckGroup($Group) {
    if($Group.Description -notcontains $ownerMarker -and [string]$Group.Description -cne $ownerMarker){throw 'Gleichnamige Exchange-Rollengruppe gehoert nicht zu diesem Setup.'}
    $assignments=@(Get-ManagementRoleAssignment -RoleAssignee $groupName)
    if($assignments.Count -ne $roleSpecs.Count){throw 'Exchange-Rollengruppe hat unerwartete Zuweisungen.'}
    foreach($spec in $roleSpecs){
        $assignment=@($assignments|Where-Object {[string]$_.Role -eq $spec.Name})
        if($assignment.Count -ne 1 -or $assignment[0].Delegating -or
           [string]$assignment[0].CustomRecipientWriteScope -ne $scopeName){throw 'Exchange-Rollengruppe hat unerwartete Rollen oder Schreibbereiche.'}
    }
}
$exchangeConnected=$false
$graphConnected=$false
try {
    foreach($module in @('Microsoft.Graph.Authentication','ExchangeOnlineManagement')){
        if(!(Get-Module -ListAvailable $module)){throw "Modul fehlt: $module. Zuerst ADMIN.md Schritt 2 ausfuehren."}
        Import-Module $module
    }
    # Vorschau erfordert nur Leserechte. Erst -Apply fordert Verwaltungsrechte an.
    $scopes=if($Apply){@('Application.ReadWrite.All','DelegatedPermissionGrant.ReadWrite.All','AppRoleAssignment.ReadWrite.All','User.Read.All')}else{@('Application.Read.All','Directory.Read.All')}
    Connect-MgGraph -TenantId $TenantId -Scopes $scopes -ContextScope Process -NoWelcome|Out-Null
    $graphConnected=$true
    $context=Get-MgContext
    if($context.TenantId -ine [string]$TenantId -or $context.Account -ine $AdminUpn -or $context.AuthType -ne 'Delegated'){throw 'Falsche Microsoft-Graph-Anmeldung. Mit dem angegebenen Kundenadmin anmelden.'}
    $editor=Graph GET ('/v1.0/users/'+[uri]::EscapeDataString($EditorUpn)+'?$select=id,userPrincipalName,accountEnabled,userType')
    if(!$editor.accountEnabled -or $editor.userType -ne 'Member' -or $editor.userPrincipalName -ine $EditorUpn){throw 'Pilotkonto muss ein aktives internes Benutzerkonto im Zielmandanten sein.'}
    Connect-ExchangeOnline -UserPrincipalName $AdminUpn -ShowBanner:$false
    $exchangeConnected=$true
    $connections=@(Get-ConnectionInformation|Where-Object {$_.State -eq 'Connected'})
    if(!$connections.Count -or @($connections|Where-Object {$_.TenantID -ine [string]$TenantId -or $_.UserPrincipalName -ine $AdminUpn}).Count){throw 'Falsche oder zusaetzliche Exchange-Sitzung. Frisches PowerShell-Fenster verwenden.'}
    $org=Get-OrganizationConfig
    if([string]$org.ExternalDirectoryOrganizationId -ine [string]$TenantId){throw 'Exchange-Organisation stimmt nicht mit der Mandanten-ID ueberein.'}
    $initialDomain=@(Get-AcceptedDomain|Where-Object {([string]$_.DomainName) -like '*.onmicrosoft.com'}|Select-Object -ExpandProperty DomainName|ForEach-Object {[string]$_})
    $frontend=FindSp $frontendId; $api=FindSp $apiId
    $graph=FindSp $graphId; $exchange=FindSp $exchangeId
    if(!$graph -or !$exchange){throw 'Microsoft Graph oder Exchange Online fehlt im Mandanten.'}
    foreach($spec in $roleSpecs){
        $parent=@(Get-ManagementRoleEntry -Identity ($spec.Parent+'\*'))
        foreach($command in $spec.Commands.Keys){
            $entry=@($parent|Where-Object Name -eq $command)
            if($entry.Count -ne 1 -or @($spec.Commands[$command]|Where-Object {$_ -notin $entry[0].Parameters -and $_ -notin @('Confirm','WhatIf')}).Count){throw "Exchange-Elternrolle oder Parameter fehlt: $($spec.Parent)/$command"}
        }
        $existing=@(Get-ManagementRole|Where-Object Name -eq $spec.Name)
        if($existing.Count){CheckRole $spec}
    }
    $scope=@(Get-ManagementScope|Where-Object Name -eq $scopeName)
    if($scope.Count -and ([string]$scope[0].RecipientFilter).Replace(' ','').Replace('(','').Replace(')','') -ine "RecipientTypeDetails-eq'MailContact'"){throw 'Gleichnamiger Exchange-Schreibbereich hat einen anderen Filter.'}
    $group=@(Get-RoleGroup|Where-Object Name -eq $groupName)
    if($group.Count){CheckGroup $group[0]}
    Write-Host "Zielmandant: $TenantId | Admin: $AdminUpn | Pilot: $EditorUpn"
    Write-Host 'Plan: Frontend und API bereitstellen; Lese-/API-Zustimmung nur fuer den Pilot; GAL.Editor nur fuer den Pilot.'
    Write-Host 'Plan: Exchange.ManageAsApp an die k8-API; sieben Exchange-Cmdlets fuer externe Mailkontakte an die Anwendung.'
    Write-Host 'Die aktuelle Produktversion erlaubt GAL.Editor auch Kontaktloeschungen. Das Pilotkonto entsprechend auswaehlen.'
    if(!$Apply){Write-Host 'VORSCHAU BEENDET. Keine k8-Zuweisung geaendert. Fuer die Einrichtung denselben Aufruf mit -Apply wiederholen.';return}
    $frontend=EnsureSp $frontendId; $api=EnsureSp $apiId
    $editorRole=@($api.appRoles|Where-Object {$_.value -ceq 'GAL.Editor' -and $_.isEnabled -and 'User' -in $_.allowedMemberTypes})
    $exchangeRole=@($exchange.appRoles|Where-Object {$_.value -ceq 'Exchange.ManageAsApp' -and $_.isEnabled -and 'Application' -in $_.allowedMemberTypes})
    if($editorRole.Count -ne 1 -or $exchangeRole.Count -ne 1){throw 'Erwartete k8- oder Exchange-App-Rolle fehlt.'}
    EnsureDelegated $frontend $graph 'OrgContact.Read.All' $editor.id
    EnsureDelegated $frontend $api 'access_as_user' $editor.id
    EnsureRole $api $editor.id $editorRole[0].id
    if($frontend.appRoleAssignmentRequired){
        if(@($frontend.appRoles|Where-Object {$_.isEnabled -and 'User' -in $_.allowedMemberTypes}).Count){throw 'Frontend verlangt eine benannte Benutzerrolle. IT muss die passende Rolle zuweisen; keine automatische Auswahl.'}
        EnsureRole $frontend $editor.id '00000000-0000-0000-0000-000000000000'
    }
    foreach($spec in $roleSpecs){
        if(!@(Get-ManagementRole|Where-Object Name -eq $spec.Name).Count){
            $null=New-ManagementRole -Name $spec.Name -Parent $spec.Parent
            foreach($entry in @(Get-ManagementRoleEntry -Identity ($spec.Name+'\*'))){
                $identity=$spec.Name+'\'+$entry.Name
                if(!$spec.Commands.ContainsKey($entry.Name)){Remove-ManagementRoleEntry -Identity $identity -Confirm:$false}
                else {
                    # Confirm/WhatIf are common cmdlet parameters and may not be stored in RBAC entries.
                    $parameters=@($spec.Commands[$entry.Name]|Where-Object {$_ -in $entry.Parameters})
                    if($parameters.Count){Set-ManagementRoleEntry -Identity $identity -Parameters $parameters}
                    else {Set-ManagementRoleEntry -Identity $identity -Parameters $null}
                }
            }
        }
        CheckRole $spec
    }
    if(!$scope.Count){$null=New-ManagementScope -Name $scopeName -RecipientRestrictionFilter "RecipientTypeDetails -eq 'MailContact'"}
    if(!$group.Count){$null=New-RoleGroup -Name $groupName -Description $ownerMarker -Roles @($roleSpecs.Name) -CustomRecipientWriteScope $scopeName}
    CheckGroup (Get-RoleGroup -Identity $groupName)
    $exoSp=@(Get-ServicePrincipal|Where-Object AppId -eq $apiId)
    if($exoSp.Count -gt 1){throw 'Exchange-Dienstprinzipal ist nicht eindeutig.'}
    if(!$exoSp.Count){
        $null=New-ServicePrincipal -AppId $apiId -ObjectId $api.id -DisplayName 'k8 Kontakte API'
        $exoSp=@(Get-ServicePrincipal|Where-Object AppId -eq $apiId)
    }
    if($exoSp.Count -ne 1 -or [string]$exoSp[0].ObjectId -ine [string]$api.id){throw 'Exchange-Dienstprinzipal passt nicht zur Kunden-Unternehmensanwendung.'}
    $members=@(Get-RoleGroupMember -Identity $groupName)
    if(!@($members|Where-Object {[string]$_.ExternalDirectoryObjectId -eq [string]$api.id -or [string]$_.Identity -eq [string]$exoSp[0].Identity}).Count){
        Add-RoleGroupMember -Identity $groupName -Member $exoSp[0].Identity
    }
    $members=@(Get-RoleGroupMember -Identity $groupName)
    if(!@($members|Where-Object {[string]$_.ExternalDirectoryObjectId -eq [string]$api.id -or [string]$_.Identity -eq [string]$exoSp[0].Identity}).Count){throw 'Exchange-Mitgliedschaft wurde nicht bestaetigt.'}
    # Application grant last: the intended Exchange scope is already in place.
    EnsureRole $exchange $api.id $exchangeRole[0].id
    [pscustomobject]@{
        result='Kundenseitige Einrichtung zurueckgelesen; App-Schreibtest noch erforderlich'
        tenantId=[string]$TenantId
        editor=$editor.userPrincipalName
        apiEnterpriseObjectId=$api.id
        exchangeOrganizationCandidates=$initialDomain
        exchangeRoleGroup=$groupName
        commands=7
        deploymentAssignedByScript=$false
        providerActivationVerified=$false
        liveContactWriteVerified=$false
    }|ConvertTo-Json -Depth 5
}finally{
    if($exchangeConnected){Disconnect-ExchangeOnline -Confirm:$false -ErrorAction SilentlyContinue|Out-Null}
    if($graphConnected){Disconnect-MgGraph -ErrorAction SilentlyContinue|Out-Null}
}
