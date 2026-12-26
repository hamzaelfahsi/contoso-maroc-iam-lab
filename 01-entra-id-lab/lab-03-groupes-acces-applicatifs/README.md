# LAB 03 — Groupes organisationnels et contrôle d'accès

## Objectif

Structurer un modèle **Group-Based Access Control (GBAC)** découplant l'organisation métier (`GG-*`) des permissions applicatives (`APP-*`), avec séparation explicite pour les fonctions Finance sensibles (préparation **SoD**).

## Architecture des groupes

```mermaid
flowchart LR
    U["Utilisateur (ex. Karim Bennani)"] --> GG["Groupe organisationnel (GG-Finance)"]
    GG -.->|"Assignation ou règle IGA"| APP["Groupe d'accès applicatif (APP-Finance-Creator)"]
    APP --> RES["Application / Ressource (ERP Finance)"]
```

> **Note licence** : l'imbrication de groupes pour l'assignation directe à certaines Enterprise Applications Entra ID a des limites selon la licence ; dans un tenant Free, affecter les utilisateurs directement aux groupes `GG-*` et `APP-*` ou piloter la correspondance via le simulateur IGA / Terraform. Avec **Entra ID P1**, on peut aussi transformer `GG-IT`, `GG-Finance` et `GG-HR` en **Dynamic Security Groups** basés sur `user.department`.

## Règle dynamique d'exemple (Entra ID P1)

```text
(user.department -eq "Informatique") -and (user.accountEnabled -eq true)
```

## Étapes

1. Créer les groupes listés dans [../../docs/matrice-rbac-sod.md](../../docs/matrice-rbac-sod.md) (ou appliquer `02-terraform-entra-iac/groups.tf`).
2. **Assigner un propriétaire (Owner)** à chaque groupe (jamais de groupe orphelin sans responsable métier).
3. Renseigner une **description claire** indiquant la finalité et le niveau de sensibilité (`SoD: Critique` pour `APP-Finance-Creator` et `APP-Finance-Approver`).
4. Vérifier les membres de chaque groupe.

## Captures réalisées (`screenshots/`)

### Les 11 groupes de sécurité `GG-*` et `APP-*` déployés par Terraform
![Liste des 11 groupes](screenshots/01-groups-list.png)
