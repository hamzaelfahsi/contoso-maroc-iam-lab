# LAB 10 — Audit Logs, Sign-in Logs, Provisioning Logs et KQL

## Objectif

Maîtriser la différence opérationnelle entre les **3 journaux principaux** de Microsoft Entra ID et savoir investiguer un incident IAM avec des requêtes **KQL** (Log Analytics / Sentinel).

## Comparatif des journaux Entra ID

| Journal | Ce qu'il trace | Exemples concrets |
|---|---|---|
| **Audit Logs** | **Changements administratifs** sur les objets de l'annuaire | Création user, ajout/retrait groupe, attribution/retrait rôle PIM, modification CA, reset SSPR |
| **Sign-in Logs** | **Tentatives d'authentification** (interactives, non-interactives, service principals, managed identities) | Erreurs `50057`/`53003`, statut MFA, onglets `Conditional Access` et `Report-only`, localisation |
| **Provisioning Logs** | **Synchronisation automatique** vers des applications SaaS (SCIM) ou Cloud Sync | Création/mise à jour/désactivation compte cible, erreurs mapping / token API |

## Requêtes KQL prêtes à l'emploi (Log Analytics / Sentinel)

### 1. Échecs de connexion liés au compte désactivé (`50057`) ou Conditional Access (`53003`)
```kql
SigninLogs
| where TimeGenerated > ago(24h)
| where ResultType in ("50057", "53003")
| project TimeGenerated, UserPrincipalName, AppDisplayName, ResultType, ResultDescription, IPAddress, ConditionalAccessStatus
| order by TimeGenerated desc
```

### 2. Alertes sur utilisation d'un compte Break-Glass
```kql
SigninLogs
| where UserPrincipalName startswith "lab-breakglass-"
| project TimeGenerated, UserPrincipalName, AppDisplayName, ResultType, IPAddress, Location
| order by TimeGenerated desc
```

### 3. Modifications sur les rôles privilégiés (incluant PIM)
```kql
AuditLogs
| where TimeGenerated > ago(7d)
| where Category == "RoleManagement"
| project TimeGenerated, ActivityDisplayName, InitiatedBy, TargetResources, Result
| order by TimeGenerated desc
```

## Preuves d'exécution (distinction claire des journaux)

### 1. *Audit Logs* — Changement administratif (`Disable account` lors du départ de Jean Dupont)
![Audit Logs Jean Dupont](../lab-12-projet-final-end-to-end/screenshots/01-jean-audit-logs.png)

### 2. *Sign-in Logs* — Échec de connexion (`50057`)
![Sign-in Logs 50057](../lab-11-troubleshooting-iam/screenshots/01-incident-disabled-50057.png)

### 3. *Sign-in Logs* — Onglet `Report-only` (évaluation Conditional Access)
![Sign-in Logs Report-only](../lab-09-conditional-access/screenshots/05-signin-report-only-tab.png)
