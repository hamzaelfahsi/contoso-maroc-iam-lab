# Module 05 — Scripts d'automatisation (PowerShell & Microsoft Graph)

Scripts opérationnels prêts à exécuter contre un tenant Microsoft Entra ID avec **PowerShell 7** et le SDK officiel **`Microsoft.Graph`**. Tous les scripts d'écriture supportent **`-WhatIf`** (`SupportsShouldProcess`).

> **Note** : aucun secret ni mot de passe en dur n'est présent dans ces scripts. Les fichiers générés dans `output/` sont automatiquement ignorés par `.gitignore`.

## Scopes Microsoft Graph minimaux (moindre privilège)

| Script | Action | Scopes délégués requis |
|---|---|---|
| `01-jml-onboarding.ps1` | Création Joiner depuis CSV RH + attributs + groupes | `User.ReadWrite.All`, `Group.ReadWrite.All` |
| `02-audit-iam-posture.ps1` | Audit comptes désactivés en groupes, rôles privilégiés, MFA | `User.Read.All`, `Group.Read.All`, `RoleManagement.Read.Directory`, `AuditLog.Read.All` |
| `03-backup-conditional-access.ps1` | Sauvegarde JSON des policies CA et Named Locations | `Policy.Read.All` |
| `04-jml-leaver-offboarding.ps1` | Désactivation, `Revoke-MgUserSignInSession`, retrait groupes, preuve JSON | `User.ReadWrite.All`, `GroupMember.ReadWrite.All`, `User.RevokeSessions.All` |

## Exemples d'exécution

```powershell
# Installer le module si absent
Install-Module Microsoft.Graph -Scope CurrentUser

# 1. Simulation d'onboarding (aucune modification réelle avec -WhatIf)
./01-jml-onboarding.ps1 `
  -TenantDomain "<TENANT_DOMAIN>.onmicrosoft.com" `
  -CsvPath "../04-sailpoint-iga-blueprint/data/hr-source-contoso-maroc.csv" `
  -WhatIf

# 2. Audit de posture IAM (exports CSV dans ./output/)
./02-audit-iam-posture.ps1

# 3. Sauvegarde Conditional Access (exports JSON dans ./output/)
./03-backup-conditional-access.ps1

# 4. Offboarding complet d'un Leaver (simulation puis exécution)
./04-jml-leaver-offboarding.ps1 -UserPrincipalName "jean.dupont@<TENANT_DOMAIN>.onmicrosoft.com" -WhatIf
```

## Captures réalisées (`screenshots/`)

### 1. Onboarding JML (`8` comptes existants détectés + création `Jean Dupont CM-1009`)
![Onboarding JML](screenshots/01-jml-onboarding.png)

### 2. Audit de posture IAM (`0` anomalie comptes désactivés, `5` attributions de rôles avant PIM)
![Audit IAM](screenshots/02-audit-iam-posture.png)

### 3. Offboarding sécurisé Leaver + garde-fou refusant de désactiver `LAB-BREAKGLASS-01`
![Offboarding et garde-fou](screenshots/03-leaver-offboarding.png)

### 4. Preuve d'offboarding JSON horodatée
![Preuve JSON](screenshots/04-leaver-proof-json.png)

### 5. Sauvegarde JSON Conditional Access (`2` policies) + audit post-PIM (`3` rôles actifs)
![Backup CA et audit post-PIM](screenshots/05-ca-backup-and-mfa-audit.png)
