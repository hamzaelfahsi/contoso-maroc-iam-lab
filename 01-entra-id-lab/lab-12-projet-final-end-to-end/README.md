# LAB 12 — Projet final End-to-End (Contoso Maroc)

## Objectif

Exécuter **une nouvelle démonstration complète de bout en bout** (sans copier les captures de LAB-04 !) combinant **Entra ID**, **Terraform**, **PowerShell/Graph**, **PIM**, **OIDC PKCE**, **Conditional Access** et **auditabilité**.

## Scénario de validation finale

1. **Provisioning IaC** : déployer les groupes, rôles et `Contoso IAM Portal` via [../../02-terraform-entra-iac](../../02-terraform-entra-iac/README.md).
2. **Joiner (`CM-1009`, Jean Dupont)** : exécuter `01-jml-onboarding.ps1 -WhatIf` puis sans `-WhatIf` (vérifier `employeeId`, `GG-Finance`, `APP-Finance-Creator`, aucun rôle admin).
3. **Protection** : vérifier MFA enregistré + évaluation **`Report-only`** / *What If* sur `CA-001` (`LAB-BREAKGLASS-01` exclu !).
4. **Contrôle SoD** : exécuter le simulateur IGA (`04-sailpoint-iga-blueprint/simulator/src/run-demo.js`) pour vérifier qu'aucun conflit critique `SOD-001` n'est présent sur Jean Dupont.
5. **Mover** : transférer Jean vers `Informatique` (retrait Finance + ajout `GG-IT` / `APP-Helpdesk`).
6. **Leaver** : exécuter `04-jml-leaver-offboarding.ps1` (désactivation + `Revoke-MgUserSignInSession` + retrait de tous les groupes + preuve JSON générée).
7. **Preuves séparées** :
   - Capturer les **Audit Logs** (création, groupes, désactivation) dans `07-jean-audit-logs.png`.
   - Capturer les **Sign-in Logs** (échec `50057` après départ) dans `08-jean-signin-logs.png`.
   - **Ne jamais confondre** les deux journaux.

## Preuves de l'exécution de bout en bout (`screenshots/` & références croisées)

### 1. *Audit Logs* de Jean Dupont (`Disable account` + mises à jour JML)
![Audit Logs Jean Dupont](screenshots/01-jean-audit-logs.png)

### 2. Onboarding automatisé + Offboarding Leaver & preuve JSON
![Onboarding JML](../../05-automation-scripts/screenshots/01-jml-onboarding.png)
![Offboarding Leaver](../../05-automation-scripts/screenshots/03-leaver-offboarding.png)

### 3. Contrôle de blocage post-départ dans *Sign-in Logs* (`50057`)
![Sign-in Logs 50057](../lab-11-troubleshooting-iam/screenshots/01-incident-disabled-50057.png)

### 4. Évaluation Conditional Access (*What If* & *Report-only*)
![What If IT](../lab-09-conditional-access/screenshots/03-whatif-ahmed-applies.png)
![Report-only tab](../lab-09-conditional-access/screenshots/05-signin-report-only-tab.png)
