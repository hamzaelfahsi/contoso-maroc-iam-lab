<#
.SYNOPSIS
    Audit de posture IAM Microsoft Entra ID (exports CSV horodatés).
.DESCRIPTION
    Exporte :
      1. Les comptes désactivés qui sont encore membres de groupes (dérive Leaver).
      2. Les attributions actives de rôles d'annuaire (contrôle RBAC / Break-Glass).
      3. Le statut d'enregistrement MFA par utilisateur.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $false)]
    [string]$TenantId,

    [Parameter(Mandatory = $false)]
    [switch]$UseExistingSession,

    [Parameter(Mandatory = $false)]
    [string]$OutputDir = "$PSScriptRoot\output"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

New-Item -ItemType Directory -Path $OutputDir -Force | Out-Null
$timestamp = Get-Date -Format 'yyyyMMdd-HHmmss'

if (-not $UseExistingSession) {
    $connectParams = @{
        Scopes    = @('User.Read.All', 'Group.Read.All', 'RoleManagement.Read.Directory', 'AuditLog.Read.All')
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

# 1. Comptes désactivés encore membres d'au moins un groupe
$disabledInGroups = [System.Collections.Generic.List[object]]::new()
$disabledUsers = Get-MgUser -Filter 'accountEnabled eq false' -All -Property Id, UserPrincipalName, DisplayName, EmployeeId

foreach ($user in $disabledUsers) {
    $memberships = Get-MgUserMemberOf -UserId $user.Id -All |
        Where-Object { $_.AdditionalProperties['@odata.type'] -eq '#microsoft.graph.group' }
    foreach ($grp in $memberships) {
        $disabledInGroups.Add([pscustomobject]@{
            UserPrincipalName = $user.UserPrincipalName
            DisplayName       = $user.DisplayName
            EmployeeId        = $user.EmployeeId
            GroupDisplayName  = $grp.AdditionalProperties['displayName']
            GroupId           = $grp.Id
        })
    }
}

$disabledFile = Join-Path $OutputDir "audit-disabled-users-in-groups-$timestamp.csv"
$disabledInGroups | Export-Csv -LiteralPath $disabledFile -Encoding UTF8

# 2. Attributions actives de rôles d'annuaire
$roleDefs = @{}
Get-MgRoleManagementDirectoryRoleDefinition -All | ForEach-Object { $roleDefs[$_.Id] = $_.DisplayName }

$roleAssignments = Get-MgRoleManagementDirectoryRoleAssignment -All | ForEach-Object {
    [pscustomobject]@{
        RoleName         = $roleDefs[$_.RoleDefinitionId]
        RoleDefinitionId = $_.RoleDefinitionId
        PrincipalId      = $_.PrincipalId
        DirectoryScopeId = $_.DirectoryScopeId
    }
}

$rolesFile = Join-Path $OutputDir "audit-active-role-assignments-$timestamp.csv"
$roleAssignments | Export-Csv -LiteralPath $rolesFile -Encoding UTF8

# 3. État d'enregistrement MFA (nécessite AuditLog.Read.All / licence compatible)
$mfaFile = Join-Path $OutputDir "audit-mfa-registration-$timestamp.csv"
try {
    $mfaDetails = Get-MgReportAuthenticationMethodUserRegistrationDetail -All -ErrorAction Stop | Select-Object `
        UserPrincipalName, IsMfaRegistered, IsMfaCapable, IsPasswordlessCapable, IsSsprRegistered, MethodsRegistered
    $mfaDetails | Export-Csv -LiteralPath $mfaFile -Encoding UTF8
}
catch {
    Write-Warning "Rapport MFA indisponible sur cette licence/permission : $($_.Exception.Message)"
}

Write-Host "Audits exportés dans : $OutputDir" -ForegroundColor Green
Write-Host "  - $disabledFile ($($disabledInGroups.Count) anomalie(s))"
Write-Host "  - $rolesFile ($($roleAssignments.Count) attribution(s))"
