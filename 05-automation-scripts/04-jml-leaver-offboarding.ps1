<#
.SYNOPSIS
    Offboarding Leaver sécurisé Microsoft Entra ID avec preuve JSON.
.DESCRIPTION
    1. Désactive le compte utilisateur.
    2. Révoque immédiatement toutes les sessions / refresh tokens actifs.
    3. Retire l'utilisateur de tous les groupes statiques (directs).
    4. Écrit une preuve d'audit JSON horodatée dans output/.
    Supporte -WhatIf.
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [Parameter(Mandatory = $true)]
    [string]$UserPrincipalName,

    [Parameter(Mandatory = $false)]
    [string]$TenantId,

    [Parameter(Mandatory = $false)]
    [switch]$UseExistingSession,

    [Parameter(Mandatory = $false)]
    [string]$OutputDir = "$PSScriptRoot\output"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if ($UserPrincipalName -match '^lab-breakglass-') {
    throw "Sécurité : ce script refuse de désactiver un compte Break-Glass ($UserPrincipalName)."
}

New-Item -ItemType Directory -Path $OutputDir -Force | Out-Null
if (-not $UseExistingSession) {
    $connectParams = @{
        Scopes    = @('User.ReadWrite.All', 'GroupMember.ReadWrite.All', 'User.RevokeSessions.All')
        NoWelcome = $true
    }
    if (-not [string]::IsNullOrWhiteSpace($TenantId)) {
        $connectParams['TenantId'] = $TenantId
    }
    Connect-MgGraph @connectParams
}

$ctx = Get-MgContext
if (-not $ctx) {
    throw "Aucune session Microsoft Graph active."
}
if ($ctx.TenantId -eq '9188040d-6c67-4c5b-b112-36a304b66dad') {
    throw "Connecté au tenant Microsoft personnel (MSA) au lieu d'Entra ID ! Relance avec -TenantId '<TON_TENANT_ID>' (après Disconnect-MgGraph)."
}

$user = Get-MgUser -UserId $UserPrincipalName -Property Id, UserPrincipalName, DisplayName, AccountEnabled, EmployeeId
$removedGroups = [System.Collections.Generic.List[string]]::new()
$skippedDynamicGroups = [System.Collections.Generic.List[string]]::new()

if ($PSCmdlet.ShouldProcess($user.UserPrincipalName, 'Désactiver le compte')) {
    Update-MgUser -UserId $user.Id -AccountEnabled:$false -ErrorAction Stop
}

if ($PSCmdlet.ShouldProcess($user.UserPrincipalName, 'Révoquer toutes les sessions actives')) {
    Revoke-MgUserSignInSession -UserId $user.Id -ErrorAction Stop | Out-Null
}

$groups = Get-MgUserMemberOf -UserId $user.Id -All |
    Where-Object { $_.AdditionalProperties['@odata.type'] -eq '#microsoft.graph.group' }

foreach ($grp in $groups) {
    $grpDetails = Get-MgGroup -GroupId $grp.Id -Property Id, DisplayName, GroupTypes
    $isDynamic = $grpDetails.GroupTypes -contains 'DynamicMembership'

    if ($isDynamic) {
        $skippedDynamicGroups.Add($grpDetails.DisplayName)
        continue
    }

    if ($PSCmdlet.ShouldProcess("$($user.UserPrincipalName) <- $($grpDetails.DisplayName)", 'Retirer du groupe')) {
        Remove-MgGroupMemberByRef -GroupId $grpDetails.Id -DirectoryObjectId $user.Id -ErrorAction Stop
        $removedGroups.Add($grpDetails.DisplayName)
    }
}

$proof = [pscustomobject]@{
    timestampUtc         = (Get-Date).ToUniversalTime().ToString('o')
    whatIf               = [bool]$WhatIfPreference
    userPrincipalName    = $user.UserPrincipalName
    employeeId           = $user.EmployeeId
    removedGroups        = $removedGroups
    skippedDynamicGroups = $skippedDynamicGroups
    sessionsRevoked      = (-not $WhatIfPreference)
    accountDisabled      = (-not $WhatIfPreference)
}

$safeName = $user.UserPrincipalName -replace '[^a-zA-Z0-9._-]', '_'
$proofFile = Join-Path $OutputDir "leaver-proof-$safeName-$(Get-Date -Format 'yyyyMMdd-HHmmss').json"
$proof | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $proofFile -Encoding UTF8

Write-Host "Preuve d'offboarding générée : $proofFile" -ForegroundColor Green
