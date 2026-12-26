<#
.SYNOPSIS
    Provisioning Joiner Microsoft Entra ID depuis le CSV RH autoritatif Contoso Maroc.
.DESCRIPTION
    Lit les employés actifs du CSV, crée les comptes manquants avec employeeId
    et attributs organisationnels, puis ajoute l'appartenance au groupe départemental.
    Supporte -WhatIf. Ne journalise jamais les mots de passe initiaux.
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [Parameter(Mandatory = $true)]
    [ValidatePattern('^[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')]
    [string]$TenantDomain,

    [Parameter(Mandatory = $false)]
    [string]$TenantId,

    [Parameter(Mandatory = $false)]
    [string]$CsvPath = "$PSScriptRoot\..\04-sailpoint-iga-blueprint\data\hr-source-contoso-maroc.csv"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function New-RandomLabPassword {
    $alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789!@#%&*-_=+'
    $bytes = New-Object byte[] 20
    [System.Security.Cryptography.RandomNumberGenerator]::Fill($bytes)
    $chars = $bytes | ForEach-Object { $alphabet[$_ % $alphabet.Length] }
    return -join $chars
}

$departmentGroupMap = @{
    'Informatique'        = 'GG-IT'
    'Ressources Humaines' = 'GG-HR'
    'Finance'             = 'GG-Finance'
    'Management'          = 'GG-Management'
}

if (-not (Test-Path -LiteralPath $CsvPath)) {
    throw "Fichier CSV introuvable : $CsvPath"
}

$connectParams = @{
    Scopes    = @('User.ReadWrite.All', 'Group.ReadWrite.All')
    NoWelcome = $true
}
if (-not [string]::IsNullOrWhiteSpace($TenantId)) {
    $connectParams['TenantId'] = $TenantId
}
Connect-MgGraph @connectParams

$ctx = Get-MgContext
if ($ctx.TenantId -eq '9188040d-6c67-4c5b-b112-36a304b66dad') {
    throw "Connecté au tenant Microsoft personnel (consumers / MSA) au lieu du tenant Entra ID ! Relance avec -TenantId '<TON_TENANT_ID>' (après Disconnect-MgGraph)."
}
Write-Host "Connecté à Microsoft Graph (TenantId=$($ctx.TenantId), Compte=$($ctx.Account))" -ForegroundColor Cyan

$rows = Import-Csv -LiteralPath $CsvPath | Where-Object { $_.hrStatus -eq 'active' }

foreach ($row in $rows) {
    $mailNickname = ("$($row.firstName).$($row.lastName)").ToLowerInvariant() -replace '\s+', ''
    $upn = "$mailNickname@$TenantDomain"

    if ([string]::IsNullOrWhiteSpace($row.employeeId)) {
        Write-Warning "Fiche ignorée (employeeId manquant) : $($row.displayName)"
        continue
    }

    $existing = Get-MgUser -Filter "userPrincipalName eq '$upn'" -ErrorAction Stop | Select-Object -First 1
    if (-not $existing) {
        if ($PSCmdlet.ShouldProcess($upn, 'Créer utilisateur Entra ID (Joiner)')) {
            $userParams = @{
                AccountEnabled    = $true
                DisplayName       = $row.displayName
                MailNickname      = $mailNickname
                UserPrincipalName = $upn
                EmployeeId        = $row.employeeId
                Department        = $row.department
                JobTitle          = $row.jobTitle
                OfficeLocation    = $row.office
                CompanyName       = 'Contoso Maroc'
                UsageLocation     = 'MA'
                PasswordProfile   = @{
                    ForceChangePasswordNextSignIn = $true
                    Password                      = New-RandomLabPassword
                }
                ErrorAction       = 'Stop'
            }
            $existing = New-MgUser @userParams
            Write-Host "[CREE] $upn (employeeId=$($row.employeeId))" -ForegroundColor Green
        }
    }
    else {
        Write-Host "[EXISTE] $upn — aucune création nécessaire." -ForegroundColor Yellow
    }

    if ($existing -and $departmentGroupMap.ContainsKey($row.department)) {
        $targetGroupName = $departmentGroupMap[$row.department]
        $group = Get-MgGroup -Filter "displayName eq '$targetGroupName'" -ErrorAction SilentlyContinue
        if ($group) {
            $memberIds = (Get-MgGroupMember -GroupId $group.Id -All).Id
            if ($memberIds -notcontains $existing.Id) {
                if ($PSCmdlet.ShouldProcess("$upn -> $targetGroupName", 'Ajouter au groupe départemental')) {
                    New-MgGroupMember -GroupId $group.Id -DirectoryObjectId $existing.Id -ErrorAction Stop
                    Write-Host "[GROUPE+] $upn -> $targetGroupName" -ForegroundColor Cyan
                }
            }
        }
        else {
            Write-Warning "Groupe introuvable : $targetGroupName (exécuter Terraform groups.tf d'abord)."
        }
    }
}

Write-Host "Onboarding JML terminé (mode WhatIf=$($WhatIfPreference))."
