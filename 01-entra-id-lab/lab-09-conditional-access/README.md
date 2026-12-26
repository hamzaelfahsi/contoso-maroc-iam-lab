# LAB 09 — Conditional Access (corrigé — Break-Glass exclu & Report-only)

## Objectif

Déployer deux politiques **Conditional Access** sécurisées en mode **`Report-only`**, vérifier leur impact réel via **What If** et l'onglet **`Report-only`** des *Sign-in Logs*, en garantissant **l'exclusion absolue des comptes de secours**.

## Prérequis critique (Microsoft Entra ID P1/P2)

- **Désactiver *Security Defaults* avant de passer une policy Conditional Access à `On`** (les deux mécanismes sont mutuellement exclusifs — Entra affiche un avertissement explicite en bas de l'éditeur CA).
- En phase `Report-only`, les politiques s'évaluent et journalisent **sans bloquer**.

## Politiques cibles

### `CA-001-Require-MFA-For-IT`
- **Include Users** : Groupe **`GG-IT`** uniquement
- **Exclude Users** : **`LAB-BREAKGLASS-01`** et **`LAB-BREAKGLASS-02`** *(vérifier visuellement que l'onglet **`Exclude`** est sélectionné — correction majeure par rapport à la v1 !)*
- **Target resources** : `Contoso IAM Portal`
- **Grant control** : `Require multifactor authentication`
- **State** : **`Report-only`** (phase initiale) → `On` après validation

### `CA-002-Block-Legacy-Authentication`
- **Include Users** : `All users`
- **Exclude Users** : `LAB-BREAKGLASS-01` et `LAB-BREAKGLASS-02`
- **Target resources** : `All cloud apps`
- **Conditions → Client apps** : `Exchange ActiveSync clients` + `Other clients`
- **Grant control** : `Block access`
- **State** : **`Report-only`** → `On` après validation

## Déploiement en tant que code (recommandé)

Voir [../../02-terraform-entra-iac/conditional_access.tf](../../02-terraform-entra-iac/conditional_access.tf) — Terraform garantit par code que les comptes Break-Glass sont **toujours** dans `excluded_users` (pas d'erreur humaine de clic !).

## Méthodologie de mise en production

1. Définir périmètre, conditions et exclusions Break-Glass.
2. Déployer en **`Report-only`** (minimum 7 à 14 jours en production).
3. Vérifier l'impact avec **What If** (IT inclus vs Break-Glass exclu vs utilisateur Finance non ciblé).
4. Analyser l'onglet **`Report-only`** des *Sign-in Logs* (pas seulement `Basic info` ni `Conditional Access`).
5. Corriger les exceptions légitimes (comptes de service, legacy apps), désactiver Security Defaults si encore actif, basculer progressivement sur **`On`**.
6. Exporter une sauvegarde JSON régulière via [../../05-automation-scripts/03-backup-conditional-access.ps1](../../05-automation-scripts/03-backup-conditional-access.ps1).

## Captures réalisées (`screenshots/`)

### 1. `CA-001` — Onglet `Exclude` prouvant l'exclusion de `LAB-BREAKGLASS-01`
![CA-001 Exclude Break-Glass](screenshots/01-ca001-exclude-breakglass.png)

### 2. `CA-002` — Blocage de l'authentification legacy (Report-only)
![CA-002 Block Legacy Auth](screenshots/02-ca002-block-legacy-auth.png)

### 3. Évaluation *What If* — Ahmed (`GG-IT`) ciblé par `CA-001`
![What If Ahmed](screenshots/03-whatif-ahmed-applies.png)

### 4. Évaluation *What If* — `LAB-BREAKGLASS-01` exclu (`0 policies found`)
![What If Break-Glass exclu](screenshots/04-whatif-breakglass-excluded.png)

### 5. Sign-in Logs — Onglet `Report-only` évaluant `CA-001` sur `Contoso IAM Portal`
![Sign-in Logs onglet Report-only](screenshots/05-signin-report-only-tab.png)
