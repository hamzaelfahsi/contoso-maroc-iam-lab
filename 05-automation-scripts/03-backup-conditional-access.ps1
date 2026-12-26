<#
.SYNOPSIS
    Sauvegarde JSON des politiques Conditional Access et Named Locations.
.DESCRIPTION
    Permet le suivi de dérive (drift detection) et la reprise après erreur de configuration.
    Exige uniquement Policy.Read.All (lecture seule).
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
        Scopes    = @('Policy.Read.All')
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

$policies = Get-MgIdentityConditionalAccessPolicy -All
$locations = Get-MgIdentityConditionalAccessNamedLocation -All

$backup = [pscustomobject]@{
    exportedAtUtc  = (Get-Date).ToUniversalTime().ToString('o')
    policyCount    = ($policies | Measure-Object).Count
    locationCount  = ($locations | Measure-Object).Count
    policies       = $policies
    namedLocations = $locations
}

$backupFile = Join-Path $OutputDir "conditional-access-backup-$timestamp.json"
$backup | ConvertTo-Json -Depth 12 | Set-Content -LiteralPath $backupFile -Encoding UTF8

Write-Host "Sauvegarde Conditional Access écrite : $backupFile" -ForegroundColor Green
Write-Host "  - Policies : $($backup.policyCount) | Named Locations : $($backup.locationCount)"
