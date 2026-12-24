#Requires -Version 7.4
# Isolated mocks only. Never imports Microsoft modules or calls a network endpoint.
$ErrorActionPreference='Stop'
$script:checks=0
$script:writes=@()
$script:badTenant=$false
$script:badExchangeTenant=$false
$script:extraRoleEntry=$false
$script:badGroup=$false
$script:grantMode='existing-user'
$script:grantScope='User.Read'
$script:rolePresent=$false
$script:applyMode=$false
$script:customEntries=@{}
$script:customScope=$null
$script:customGroup=$null
$script:exchangePrincipal=$null
$script:exchangeMembers=@()
$script:appliedRoles=@()
$fixtureTenant='11111111-2222-3333-4444-555555555555'
$fixtureAdmin='admin@example.test'
$fixtureEditor='pilot@example.test'
function Assert($Condition,[string]$Message){if(!$Condition){throw $Message};$script:checks++}
function MustFail([scriptblock]$Work,[string]$Pattern){$failed=$false;try{& $Work}catch{$failed=$true;Assert ($_.Exception.Message -match $Pattern) $_.Exception.Message};Assert $failed 'Expected rejection missing'}
function Get-Module {param($ListAvailable) [pscustomobject]@{Name='mock'}}
function Import-Module {param($Name)}
function Connect-MgGraph {param($TenantId,$Scopes,$ContextScope,[switch]$NoWelcome)}
function Disconnect-MgGraph {param($ErrorAction)}
function Get-MgContext {[pscustomobject]@{TenantId=if($script:badTenant){'wrong-tenant'}else{$fixtureTenant};Account=$fixtureAdmin;AuthType='Delegated'}}
function Connect-ExchangeOnline {param($UserPrincipalName,$ShowBanner)}
function Disconnect-ExchangeOnline {param($Confirm,$ErrorAction)}
function Get-ConnectionInformation {[pscustomobject]@{State='Connected';TenantID=if($script:badExchangeTenant){'wrong-tenant'}else{$fixtureTenant};UserPrincipalName=$fixtureAdmin}}
function Get-OrganizationConfig {throw 'Installer must not require organization properties for tenant validation'}
function Get-AcceptedDomain {[pscustomobject]@{DomainName='fixture.onmicrosoft.com'}}
function Get-ManagementRoleEntry {
    param($Identity)
    $parts=$Identity.Split('\');$name=$parts[0];$command=$parts[1]
    if($script:applyMode -and $script:customEntries.ContainsKey($name)){
        $script:customEntries[$name]|Where-Object {$command -eq '*' -or $_.Name -eq $command}
        return
    }
    $spec=@($roleSpecs|Where-Object {$_.Parent -eq $name -or $_.Name -eq $name})[0]
    # Independent parent-role membership detects incorrect installer mappings.
    $parentCommands=@{
        'Mail Recipients'=@('Get-MailContact','Get-Contact','Set-Contact','Set-MailContact')
        'Mail Recipient Creation'=@('New-MailContact','Remove-MailContact')
        'View-Only Configuration'=@('Get-AcceptedDomain')
    }
    $keys=if($parentCommands.ContainsKey($name)){$parentCommands[$name]}else{$spec.Commands.Keys}
    foreach($key in $keys){if($command -eq '*' -or $command -eq $key){[pscustomobject]@{Name=$key;Parameters=@($spec.Commands[$key]|Where-Object {$_ -ne 'Confirm'})}}}
    if($script:extraRoleEntry -and $name -like 'k8-*' -and $command -eq '*'){[pscustomobject]@{Name='Set-Mailbox';Parameters=@('Identity')}}
}
function Get-ManagementRole {foreach($name in $script:customEntries.Keys){[pscustomobject]@{Name=$name}}}
function Get-ManagementScope {$script:customScope}
function Get-RoleGroup {param($Identity) $script:customGroup}
function New-ManagementRole {param($Name,$Parent)
    $script:customEntries[$Name]=@(Get-ManagementRoleEntry ($Parent+'\*'))+@([pscustomobject]@{Name='Set-Mailbox';Parameters=@('Identity')})
}
function Remove-ManagementRoleEntry {param($Identity,$Confirm)
    $parts=$Identity.Split('\');$script:customEntries[$parts[0]]=@($script:customEntries[$parts[0]]|Where-Object Name -ne $parts[1])
}
function Set-ManagementRoleEntry {param($Identity,$Parameters)
    $parts=$Identity.Split('\');($script:customEntries[$parts[0]]|Where-Object Name -eq $parts[1]).Parameters=@($Parameters|Where-Object {$null -ne $_})
}
function New-ManagementScope {param($Name,$RecipientRestrictionFilter)
    $script:customScope=[pscustomobject]@{Name=$Name;RecipientFilter=$RecipientRestrictionFilter}
}
function New-RoleGroup {param($Name,$Description,$Roles,$CustomRecipientWriteScope)
    Assert ($Roles.Count -eq 3) 'Incorrect role count'
    Assert ($CustomRecipientWriteScope -eq 'k8-Kontakte-v1-Mailkontakte') 'Unscoped Exchange group'
    $script:customGroup=[pscustomobject]@{Name=$Name;Description=$Description}
}
function Get-ServicePrincipal {$script:exchangePrincipal}
function New-ServicePrincipal {param($AppId,$ObjectId,$DisplayName)
    $script:exchangePrincipal=[pscustomobject]@{AppId=$AppId;ObjectId=$ObjectId;Identity='exchange-sp'}
}
function Get-RoleGroupMember {param($Identity) $script:exchangeMembers}
function Add-RoleGroupMember {param($Identity,$Member)
    Assert ($Member -eq 'exchange-sp') 'Human assigned to service role group'
    $script:exchangeMembers=@([pscustomobject]@{Identity=$Member;ExternalDirectoryObjectId=$script:exchangePrincipal.ObjectId})
}
function Get-ManagementRoleAssignment {
    param($RoleAssignee)
    foreach($spec in $roleSpecs){[pscustomobject]@{Role=$spec.Name;Delegating=$false;CustomRecipientWriteScope=if($script:badGroup){'Organization'}else{$scopeName}}}
}
function Invoke-MgGraphRequest {
    param($Method,$Uri,$OutputType,$Body,$ContentType)
    if($Method -ne 'GET'){$script:writes+=@{method=$Method;uri=$Uri;body=$Body};$payload=$Body|ConvertFrom-Json
        if($Uri -like '*oauth2PermissionGrants*'){$script:grantScope=$payload.scope}
        if($Uri -like '*appRoleAssignedTo'){$script:rolePresent=$true}
        if($Uri -like '*appRoleAssignedTo'){$script:appliedRoles+=@([pscustomobject]@{uri=$Uri;principalId=$payload.principalId;appRoleId=$payload.appRoleId})}
        return [pscustomobject]@{id='new-id'}
    }
    if($Uri -like '*/users/*'){return [pscustomobject]@{id='pilot-id';accountEnabled=$true;userType='Member';userPrincipalName=$fixtureEditor}}
    if($Uri -like '*oauth2PermissionGrants*'){
        $grant=[pscustomobject]@{id='grant-id';scope=$script:grantScope;principalId='pilot-id';consentType=if($script:grantMode -eq 'all'){ 'AllPrincipals' }else{ 'Principal' }}
        return [pscustomobject]@{value=@($grant)}
    }
    if($Uri -like '*appRoleAssignedTo'){
        if($script:applyMode){return [pscustomobject]@{value=@($script:appliedRoles|Where-Object uri -eq $Uri)}}
        return [pscustomobject]@{value=@(if($script:rolePresent){[pscustomobject]@{principalId='pilot-id';appRoleId='role-id'}})}
    }
    if($Uri -like '*servicePrincipals?*'){
        $id=([uri]::UnescapeDataString($Uri) -split "'")[1]
        return [pscustomobject]@{value=@([pscustomobject]@{id=$id;appId=$id;accountEnabled=$true;appRoleAssignmentRequired=$false;
            appRoles=@([pscustomobject]@{id='editor-role';value='GAL.Editor';isEnabled=$true;allowedMemberTypes=@('User')},[pscustomobject]@{id='exchange-role';value='Exchange.ManageAsApp';isEnabled=$true;allowedMemberTypes=@('Application')});
            oauth2PermissionScopes=@([pscustomobject]@{value='OrgContact.Read.All';isEnabled=$true},[pscustomobject]@{value='access_as_user';isEnabled=$true})})}
    }
    throw "Unexpected mock request: $Method $Uri"
}
$scriptFile=Join-Path $PSScriptRoot '../scripts/Initialize-K8Customer.ps1'
. $scriptFile -TenantId $fixtureTenant -AdminUpn $fixtureAdmin -EditorUpn $fixtureEditor
Assert ($script:writes.Count -eq 0) 'Preview issued a write'
$script:badExchangeTenant=$true
MustFail {. $scriptFile -TenantId $fixtureTenant -AdminUpn $fixtureAdmin -EditorUpn $fixtureEditor -Apply} 'Falsche oder zusaetzliche Exchange-Sitzung'
$script:badExchangeTenant=$false
Assert ($script:writes.Count -eq 0) 'Wrong Exchange tenant issued a write'
$script:badTenant=$true
MustFail {. $scriptFile -TenantId $fixtureTenant -AdminUpn $fixtureAdmin -EditorUpn $fixtureEditor} 'Falsche Microsoft-Graph-Anmeldung'
$script:badTenant=$false
Assert ($script:writes.Count -eq 0) 'Wrong tenant issued a write'
$resource=[pscustomobject]@{id='resource-id';oauth2PermissionScopes=@([pscustomobject]@{value='OrgContact.Read.All';isEnabled=$true})}
$client=[pscustomobject]@{id='client-id'}
EnsureDelegated $client $resource 'OrgContact.Read.All' 'pilot-id'
Assert ($script:grantScope -match 'User.Read') 'Existing scope was lost'
Assert ($script:grantScope -match 'OrgContact.Read.All') 'Required scope missing'
Assert ($script:writes[-1].method -eq 'PATCH') 'Existing principal grant should be merged'
$before=$script:writes.Count
EnsureDelegated $client $resource 'OrgContact.Read.All' 'pilot-id'
Assert ($script:writes.Count -eq $before) 'Grant rerun not idempotent'
$script:grantMode='all'
EnsureDelegated $client $resource 'OrgContact.Read.All' 'pilot-id'
Assert ($script:writes.Count -eq $before) 'Existing tenant consent unnecessarily changed'
EnsureRole $resource 'pilot-id' 'role-id'
$before=$script:writes.Count
EnsureRole $resource 'pilot-id' 'role-id'
Assert ($script:writes.Count -eq $before) 'Role rerun not idempotent'
CheckRole $roleSpecs[0]
$script:extraRoleEntry=$true
MustFail {CheckRole $roleSpecs[0]} 'Exchange-Rolle weicht'
$script:extraRoleEntry=$false
$group=[pscustomobject]@{Description=$ownerMarker}
CheckGroup $group
$script:badGroup=$true
MustFail {CheckGroup $group} 'unerwartete Rollen oder Schreibbereiche'
$script:badGroup=$false
$script:applyMode=$true
$script:grantMode='existing-user'
. $scriptFile -TenantId $fixtureTenant -AdminUpn $fixtureAdmin -EditorUpn $fixtureEditor -Apply
Assert ($script:customEntries.Count -eq 3) 'Custom Exchange roles missing'
Assert ($script:exchangeMembers.Count -eq 1) 'Exchange service membership missing'
Assert (@($script:customEntries.Values|ForEach-Object {$_}|Where-Object Name -eq 'Set-Mailbox').Count -eq 0) 'Mailbox command retained'
Assert (@($script:appliedRoles|Where-Object {$_.principalId -eq 'pilot-id' -and $_.appRoleId -eq 'editor-role'}).Count -eq 1) 'Pilot editor assignment missing'
Assert (@($script:appliedRoles|Where-Object {$_.principalId -eq '90a1065f-11e3-455d-be51-b147bb3bc4d1' -and $_.appRoleId -eq 'exchange-role'}).Count -eq 1) 'Exchange permission assigned to wrong principal'
$before=$script:writes.Count
. $scriptFile -TenantId $fixtureTenant -AdminUpn $fixtureAdmin -EditorUpn $fixtureEditor -Apply
# The compact grant fixture has one row for all resources, so each pass merges scopes;
# role assignments and Exchange configuration must still be unique.
Assert ($script:exchangeMembers.Count -eq 1) 'Rerun duplicated service membership'
Assert (@($script:appliedRoles|Where-Object appRoleId -eq 'editor-role').Count -eq 1) 'Rerun duplicated pilot role'
Assert ($script:customEntries.Count -eq 3) 'Rerun duplicated Exchange roles'
Write-Output "$script:checks setup checks passed (mocks; no customer changes)."
