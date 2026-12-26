# LAB 02 — Provisioning des utilisateurs

## Objectif

Créer et qualifier les 8 identités cloud de **Contoso Maroc** avec des attributs propres — notamment **`employeeId`**, utilisé comme **clé de corrélation immuable** dans le module SailPoint/IGA et les scripts d'automatisation.

## Jeu de données

Utiliser la table complète de [../../docs/matrice-rbac-sod.md](../../docs/matrice-rbac-sod.md) (`CM-1001` à `CM-1008`).

## Deux méthodes d'exécution

1. **Portail Entra ID** : *Users → New user → Create new user*, renseigner `User principal name`, `Display name`, `Department`, `Job title`, `Office location`, `Employee ID`.
2. **Automatisé (recommandé)** :
   - Via Terraform : [../../02-terraform-entra-iac/users.tf](../../02-terraform-entra-iac/users.tf)
   - Via PowerShell Microsoft Graph : [../../05-automation-scripts/01-jml-onboarding.ps1](../../05-automation-scripts/01-jml-onboarding.ps1)

## Vérifications fonctionnelles

- Tester la connexion d'un compte standard (`ahmed.bennani@<TENANT_DOMAIN>.onmicrosoft.com`).
- Vérifier l'événement dans *Sign-in Logs* (application, statut, heure UTC).
- Désactiver temporairement le compte (`Account enabled = No`), tenter une connexion, vérifier l'échec (`50057`), puis réactiver.

## Retour d'expérience / Points de vigilance

- **Pourquoi `employeeId` ?** Un nom ou un email peut changer (mariage, homonymie, changement de domaine), mais l'identifiant RH reste stable et fiable pour corréler les comptes entre Entra ID, SailPoint, OpenDJ et les applications SaaS.
- Désactiver un compte **ne révoque pas immédiatement les jetons de session actifs** : en cas de départ urgent, il faut aussi déclencher `Revoke sessions` (voir LAB-04).

## Preuves d'exécution

Les 8 employés (`CM-1001` à `CM-1008`) ont été provisionnés via Terraform ([users.tf](../../02-terraform-entra-iac/users.tf)) avec `usage_location = "MA"`, puis vérifiés par le script d'onboarding Microsoft Graph ([01-jml-onboarding.ps1](../../05-automation-scripts/01-jml-onboarding.ps1)) qui confirme les 8 identités existantes avant d'ajouter `Jean Dupont (CM-1009)` :

![Validation des 8 utilisateurs et ajout de Jean Dupont](../../05-automation-scripts/screenshots/01-jml-onboarding.png)

*(Le test de blocage `50057` après désactivation est documenté au [LAB 11](../lab-11-troubleshooting-iam/README.md).)*
