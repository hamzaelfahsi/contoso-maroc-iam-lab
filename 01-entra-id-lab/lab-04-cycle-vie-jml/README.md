# LAB 04 — Cycle de vie des identités (Joiner / Mover / Leaver)

## Objectif

Exécuter un cycle **JML** complet pour **Jean Dupont** (`CM-1009`) en s'assurant que **les droits obsolètes sont retirés avant/pendant le transfert** (pas d'accumulation de privilèges) et que **les sessions actives sont révoquées** au départ.

## Flux JML complet

```mermaid
flowchart LR
    J["JOINER : Création + employeeId + GG-Finance + APP-Finance-Creator"] --> M["MOVER : Dept Informatique + retrait Finance + ajout GG-IT / APP-Helpdesk"]
    M --> L["LEAVER : Compte désactivé + Revoke sessions + retrait de tous les groupes + Audit"]
```

## Étapes

### 1. Arrivée (Joiner)
- Créer `jean.dupont@<TENANT_DOMAIN>.onmicrosoft.com` (`CM-1009`, `Finance`, `Analyste Financier`, `Rabat`).
- Ajouter à `GG-Finance` et `APP-Finance-Creator` (jamais `APP-Finance-Approver` — règle `SOD-001`).

### 2. Mobilité interne (Mover)
- Mettre à jour `Department = Informatique`, `Job title = Analyste Support`.
- **Retirer d'abord** `GG-Finance` et `APP-Finance-Creator` (prévention du *privilege creep*).
- **Ajouter ensuite** `GG-IT` et `APP-Helpdesk`.

### 3. Départ (Leaver)
- Désactiver le compte (`Account enabled = No`).
- Cliquer sur **Revoke sessions** (invalide immédiatement les refresh tokens — sinon un attaquant pourrait garder une session active temporairement).
- Retirer toutes les appartenances aux groupes et vérifications de rôles (via portail ou [../../05-automation-scripts/04-jml-leaver-offboarding.ps1](../../05-automation-scripts/04-jml-leaver-offboarding.ps1)).
- Tenter une connexion et vérifier l'échec (`50057`) dans *Sign-in Logs*.
- Vérifier les opérations de modification dans *Audit Logs*.

## Concept avancé (Entra ID Governance)

En entreprise avec licence **Entra ID Governance**, ces étapes s'automatisent via **Lifecycle Workflows** (*Joiner*, *Mover*, *Leaver* déclenchés par `employeeHireDate` / `employeeLeaveDateTime`) ou via une plateforme IGA (**SailPoint ISC**, voir module 04).

## Preuves d'exécution (automatisées via Microsoft Graph)

### 1. Création Joiner (`CM-1009`) et affectation groupe
![Onboarding JML Jean Dupont](../../05-automation-scripts/screenshots/01-jml-onboarding.png)

### 2. Offboarding Leaver (désactivation, `Revoke sessions`, retrait `GG-IT` et garde-fou Break-Glass)
![Offboarding Leaver et garde-fou Break-Glass](../../05-automation-scripts/screenshots/03-leaver-offboarding.png)

### 3. Preuve JSON d'offboarding générée
![Preuve JSON d'offboarding](../../05-automation-scripts/screenshots/04-leaver-proof-json.png)

### 4. Vérification de blocage `50057` dans *Sign-in Logs*
![Erreur 50057 après désactivation](../../01-entra-id-lab/lab-11-troubleshooting-iam/screenshots/01-incident-disabled-50057.png)
