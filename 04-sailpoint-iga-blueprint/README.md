# Module 04 — SailPoint ISC (Blueprint) & Simulateur IGA / SCIM 2.0 (Node.js)

> **Transparence** : ce module est composé de **deux parties distinctes** :
> 1. **`sailpoint-isc-config/` — Blueprint Config-as-Code (sans tenant SailPoint live)** : modélise l'architecture cible SailPoint Identity Security Cloud (ISC) pour Contoso Maroc (Identity Profile, Transforms, Access Profiles, Roles, règles SoD, campagne de certification, Workflow et requêtes API REST).
> 2. **`simulator/` — Simulateur exécutable & testé en Node.js pur** : exécute réellement les concepts IGA (agrégation CSV RH, corrélation multi-clés, détection de comptes orphelins, calcul du cycle de vie JML, **détection de conflits SoD**, détection d'un compte Leaver encore actif dans l'ERP) **+ un serveur HTTP SCIM 2.0 local**.

## Pourquoi pas de captures SailPoint ?

SailPoint ne propose pas de tenant d'essai gratuit en libre-service pour les particuliers. Les deux voies officielles et légales sont :
- Un accès entreprise ou partenaire SailPoint.
- Le programme **SailPoint Developer Community Ambassador** (tenant développeur gratuit obtenu à partir de 400 points de contribution sur `developer.sailpoint.com`).

> **Périmètre exact** : ce module ne repose pas sur un tenant SailPoint de production ; il modélise les objets et API officiels d'Identity Security Cloud tout en exécutant réellement la logique d'agrégation, de corrélation, de contrôle SoD et de provisioning SCIM 2.0 via le simulateur Node.js.

## Flux de données modélisé

```mermaid
flowchart LR
    HR["data/hr-source-contoso-maroc.csv"] --> ENG["Moteur IGA (src/iga-engine.js)"]
    ENTRA["data/target-entra-accounts.json"] --> ENG
    ERP["data/target-erp-accounts.json"] --> ENG
    CONF["sailpoint-isc-config/ (Roles & SoD)"] --> ENG
    ENG --> REP["Rapport d'audit (MD / JSON)"]
    ENG -->|"Actions JML"| SCIM["Serveur SCIM 2.0 (127.0.0.1:8088)"]
```

## Exécuter le simulateur et les tests

Aucune dépendance `npm install` requise (Node.js ≥ 20).

```powershell
cd 04-sailpoint-iga-blueprint/simulator

# Lancer la suite de tests automatisés (moteur IGA + API SCIM 2.0)
node --test

# Lancer la démonstration complète sur le jeu de données Contoso Maroc
node src/run-demo.js

# Démarrer le serveur SCIM 2.0 local (Ctrl+C pour arrêter)
node src/scim-server.js
```

## Captures réalisées (`screenshots/`)

### 1. Tests automatisés (`node --test` : 2/2 PASS) & rapport d'audit IGA complet
![Tests et démo IGA](screenshots/01-iga-tests-and-demo.png)

### 2. Serveur HTTP SCIM 2.0 local (`POST` → `GET ?filter` → `PATCH` → `DELETE`)
![Cycle SCIM 2.0 live](screenshots/02-scim2-live-cycle.png)

## Anomalies volontairement injectées dans le jeu de données

Le moteur IGA doit automatiquement détecter :
1. **Conflit critique `SOD-001`** : `CM-1006` (Karim Bennani) détient simultanément `APP-Finance-Creator` et `APP-Finance-Approver` dans Entra ID.
2. **Conflit élevé `SOD-002`** : aucun par défaut, mais vérifié automatiquement sur chaque identité (testé dans `test/iga-engine.test.js`).
3. **Leaver encore actif dans l'ERP** : `CM-1010` (Tariq Zaki) est `terminated` dans le CSV RH mais son compte ERP reste `active: true` (scénario classique d'entretien IAM !).
4. **Compte orphelin** : `svc-legacy-export@contosomaroc.lab` dans Entra ID n'est corrélé à aucune fiche RH ni propriétaire.
5. **Corrélation de secours (fallback email)** : un compte cible sans `employeeId` est corrélé par `mail` et signalé en revue pour fiabiliser la clé RH.
6. **Qualité de données RH** : `CM-1011` (pré-embauche sans département) est signalé avant provisioning.
7. **Mobilité (Mover)** : `CM-1009` (Jean Dupont) passe de `Finance` à `Informatique` → retrait `APP-Finance-Creator`, ajout `GG-IT` et `APP-Helpdesk`.
