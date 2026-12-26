<p align="center">
  <img src="docs/assets/banner.svg" alt="Contoso Maroc — IAM Modernization Lab" width="100%" />
</p>

<p align="center">
  <a href="https://github.com/hamzaelfahsi/contoso-maroc-iam-lab/actions/workflows/ci.yml">
    <img src="https://github.com/hamzaelfahsi/contoso-maroc-iam-lab/actions/workflows/ci.yml/badge.svg?style=for-the-badge" alt="IAM Lab CI"/>
  </a>
  <img src="https://img.shields.io/badge/Microsoft%20Entra%20ID-Zero%20Trust-0078D4?style=for-the-badge&logo=microsoftazure&logoColor=white" alt="Microsoft Entra ID"/>
  <img src="https://img.shields.io/badge/Terraform-%3E%3D%201.6-7B42BC?style=for-the-badge&logo=terraform&logoColor=white" alt="Terraform"/>
  <img src="https://img.shields.io/badge/azuread-v3.10-5C2D91?style=for-the-badge" alt="azuread v3.10"/>
  <img src="https://img.shields.io/badge/azurerm-v5.16-0089D6?style=for-the-badge" alt="azurerm v5.16"/>
  <img src="https://img.shields.io/badge/Node.js-%3E%3D%2020-339933?style=for-the-badge&logo=nodedotjs&logoColor=white" alt="Node.js"/>
  <img src="https://img.shields.io/badge/License-MIT-0ea5e9?style=for-the-badge" alt="License MIT"/>
</p>

<p align="center">
  <a href="#architecture-globale">Architecture</a> ·
  <a href="#transparence-sur-le-statut-de-chaque-module">Modules</a> ·
  <a href="#démarrage-rapide-exécutable-immédiatement-sans-cloud">Démarrage rapide</a> ·
  <a href="docs/progression-a-z.md">Progression A→Z</a> ·
  <a href="SECURITY.md">Sécurité</a>
</p>

> Laboratoire portfolio complet couvrant la gestion des identités et des accès (IAM) de bout en bout : **Microsoft Entra ID**, **Terraform (`azuread` + `azurerm` modulaire)**, **ForgeRock / Open Identity Platform (Docker)**, **SailPoint Identity Security Cloud (Blueprint + simulateur Node.js / SCIM 2.0)** et **automatisation PowerShell / Microsoft Graph**.

## Transparence sur le statut de chaque module

Ce dépôt distingue explicitement ce qui est **exécuté en direct**, **exécutable en local** ou **modélisé en architecture** (aucune expérience de production fictive).

| Module | Technologie | Statut | Prérequis |
|---|---|---|---|
| [01-entra-id-lab](01-entra-id-lab/README.md) | Microsoft Entra ID (12 labs : PIM, Passkey, SSPR, OIDC PKCE, CA, 6 incidents) | ✅ **Réalisé en direct** sur tenant lab Entra ID P2 | Tenant Entra ID + essai P2 |
| [02-terraform-entra-iac](02-terraform-entra-iac/README.md) | Terraform (`hashicorp/azuread` `~> 3.10.0`) | ✅ **Déployé (`54` ressources)** puis `CA` (`+2` en *Report-only*) | Terraform CLI + Azure CLI |
| [03-forgerock-community-docker](03-forgerock-community-docker/README.md) | OpenDJ + OpenAM (stack communautaire Open Identity Platform) | ✅ **Déployé en Docker local** (`ldapsearch` 8 users + OpenAM + client OIDC) | Docker Desktop |
| [04-sailpoint-iga-blueprint](04-sailpoint-iga-blueprint/README.md) | SailPoint ISC (Blueprint) + simulateur IGA / SCIM 2.0 (Node.js) | ✅ **Blueprint sans tenant SailPoint** + **simulateur & SCIM 2.0 testés (`2/2`)** | Node.js ≥ 20 |
| [05-automation-scripts](05-automation-scripts/README.md) | PowerShell + Microsoft Graph SDK | ✅ **Exécuté en direct** (JML Joiner/Leaver, 3 audits CSV, backup CA, garde-fou BG) | PowerShell 7 + `Microsoft.Graph` |
| [06-terraform-azure-architecture](06-terraform-azure-architecture/README.md) | Terraform modulaire (`hashicorp/azurerm` `~> 5.16.0` + `azuread`) | ✅ **Déployé dans `francecentral`** (VNet/NSG, Key Vault RBAC, LAW, MI, Storage, pont RBAC) | Terraform CLI + abonnement Azure |

> **Pourquoi SailPoint et ForgeRock sont présentés ainsi ?**
> - **SailPoint ISC** ne propose pas de tenant gratuit en libre-service pour les particuliers (accès via entreprise, partenaire ou programme *Developer Community Ambassador* à 400 points). Les payloads JSON/API sont donc documentés comme *Blueprint*, et la logique IGA (agrégation, corrélation, SoD, JML, SCIM 2.0) est **réellement exécutée et testée** via le simulateur Node.js.
> - **ForgeRock** (racheté par **Ping Identity**) réserve ses binaires commerciaux (AM/IDM/DS) aux clients/partenaires. Ce lab utilise les forks open-source maintenus par la communauté **Open Identity Platform** (`openidentityplatform/opendj` et `openidentityplatform/openam`, licence CDDL) pour pratiquer réellement LDAP, SSO, OAuth 2.0 / OIDC PKCE et SAML 2.0 en local.

---

## Architecture globale

```mermaid
flowchart LR
    HR["Source RH autoritative (CSV Contoso Maroc)"] --> IGA["Couche IGA (Blueprint SailPoint ISC + Simulateur Node.js)"]
    IGA -->|"Provisioning SCIM 2.0 / Graph"| ENTRA["Microsoft Entra ID (Cloud IdP)"]
    IGA -->|"Règles LDAP / IDM"| OPENDJ["OpenDJ (LDAPv3 Docker)"]
    TF["Terraform azuread v3.10"] -->|"IaC (users, groupes, rôles, apps, CA)"| ENTRA
    TFAZ["Terraform azurerm v5.16 (modules)"] -->|"VNet/NSG, Key Vault RBAC, LAW, Managed Identity"| AZ["Plateforme Azure"]
    ENTRA -->|"Azure RBAC (GG-IT-IAM, GG-Management)"| AZ
    PS["PowerShell / Microsoft Graph"] -->|"JML + Audits CSV/JSON"| ENTRA
    OPENDJ --> OPENAM["OpenAM (AM / OIDC PKCE / SAML 2.0)"]
    ENTRA -->|"OIDC Auth Code + PKCE / SAML"| APP["Contoso IAM Portal"]
    OPENAM -->|"Fédération / SSO"| APP
    ENTRA --> LOGS["Audit Logs, Sign-in Logs et KQL"]
```

---

## Structure du dépôt

```text
LAB2/
├── README.md
├── .gitignore
├── .github/workflows/ci.yml
├── 01-entra-id-lab/                 # Parcours pratique Entra ID (12 labs corrigés)
├── 02-terraform-entra-iac/          # Infrastructure-as-Code Entra ID (hashicorp/azuread)
├── 03-forgerock-community-docker/   # Docker Compose OpenDJ + OpenAM + LDIF Contoso Maroc
├── 04-sailpoint-iga-blueprint/      # Configs ISC JSON/HTTP + simulateur IGA & serveur SCIM 2.0
├── 05-automation-scripts/           # Scripts PowerShell Microsoft Graph (JML, audit, backup CA)
├── 06-terraform-azure-architecture/ # Architecture Azure modulaire Terraform (VNet, KV RBAC, LAW, MI)
└── docs/                            # Architecture, matrices RBAC/SoD, comparatif, guide captures
```

---

## Aperçu visuel (preuves d'exécution)

<table>
  <tr>
    <td align="center" width="50%">
      <img src="01-entra-id-lab/lab-09-conditional-access/screenshots/01-ca001-exclude-breakglass.png" alt="Conditional Access Exclude Break-Glass"/>
      <br/><sub><b>Conditional Access (Report-only)</b> — <code>LAB-BREAKGLASS-01</code> garanti exclu</sub>
    </td>
    <td align="center" width="50%">
      <img src="06-terraform-azure-architecture/screenshots/02-rg-overview.png" alt="Architecture Azure Terraform"/>
      <br/><sub><b>Architecture Azure Terraform</b> — VNet, NSG, Key Vault RBAC, LAW, MI, Storage</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="03-forgerock-community-docker/screenshots/03-openam-datastore-users.png" alt="OpenAM OpenDJ"/>
      <br/><sub><b>ForgeRock / Open Identity Platform</b> — OpenAM relié à OpenDJ (Docker)</sub>
    </td>
    <td align="center" width="50%">
      <img src="04-sailpoint-iga-blueprint/screenshots/02-scim2-live-cycle.png" alt="SCIM 2.0 Live"/>
      <br/><sub><b>Simulateur IGA &amp; SCIM 2.0</b> — Cycle HTTP JML complet exécuté en local</sub>
    </td>
  </tr>
</table>

---

## Démarrage rapide (exécutable immédiatement sans cloud)

Le simulateur IGA / SCIM 2.0 fonctionne sans dépendance externe (Node.js pur) :

```powershell
cd 04-sailpoint-iga-blueprint/simulator
node --test
node src/run-demo.js
```

Pour lancer le serveur SCIM 2.0 local (`http://127.0.0.1:8088/scim/v2`) :

```powershell
node src/scim-server.js
```

Pour installer les prérequis CLI sur Windows (`terraform`, `docker`, `az`, `pwsh`, `Microsoft.Graph`), voir [docs/installation-outils-windows.md](docs/installation-outils-windows.md).

---

## Documentation transversale

- [docs/architecture-globale.md](docs/architecture-globale.md) — Schémas Mermaid détaillés (JML, OIDC PKCE, SAML 2.0, dépannage IAM)
- [docs/matrice-rbac-sod.md](docs/matrice-rbac-sod.md) — Annuaire Contoso Maroc, groupes, rôles RBAC/PIM, compte Break-Glass et règles SoD
- [docs/comparatif-entra-sailpoint-forgerock.md](docs/comparatif-entra-sailpoint-forgerock.md) — Quand utiliser Entra ID, SailPoint ISC ou ForgeRock / Ping Identity
- [docs/guide-captures-anonymisees.md](docs/guide-captures-anonymisees.md) — Checklist exacte des captures propres (sans IP, sans Tenant ID, sans overlay GPU)
- [docs/installation-outils-windows.md](docs/installation-outils-windows.md) — Installation des CLI sur Windows 11/10

---

## Règles de sécurité et d'hygiène du dépôt

- **Aucun secret, mot de passe, client secret, token, clé privée, `.tfstate` ou `.tfvars` réel** n'est versionné (bloqué par `.gitignore`).
- Tous les identifiants sensibles (Tenant ID, Subscription ID, Client ID, adresses IP publiques, emails personnels) sont remplacés par des placeholders (`<TENANT_ID>`, `<SUBSCRIPTION_ID>`, `<CLIENT_ID>`) dans le code et anonymisés dans les **46 captures publiées**.
- Les comptes utilisés appartiennent à l'organisation fictive **Contoso Maroc**.
- Les politiques Conditional Access sont déployées en mode **`enabledForReportingButNotEnforced`** (*Report-only*), avec exclusion explicite du compte de secours **`LAB-BREAKGLASS-01`** (`LAB-BREAKGLASS-02` recommandé en production).

---

## Compétences d'ingénierie IAM démontrées

1. **Architecture IAM de bout en bout** : séparation authentification, autorisation, fédération, provisioning et gouvernance (IdP, IGA, PAM/PIM).
2. **Sécurité opérationnelle Zero Trust** : gestion stricte des comptes Break-Glass, moindre privilège, activation JIT via **PIM**, règles **SoD**, révocation de sessions, *Report-only* et *What If*.
3. **Protocoles modernes** : OAuth 2.0 + OpenID Connect (**Authorization Code + PKCE** au lieu de l'ancien Implicit Flow), SAML 2.0, LDAPv3 et **SCIM 2.0**.
4. **Automatisation & Infrastructure-as-Code** : Terraform modulaire (**`azuread` v3.10** & **`azurerm` v5.16**), scripts PowerShell / Microsoft Graph (`-WhatIf`), pipeline CI GitHub Actions et simulateur IGA/SCIM testé.
5. **Rigueur documentaire & transparence** : distinction claire entre environnements cloud déployés, stack OpenAM/OpenDJ locale sous Docker et *blueprint* SailPoint ISC sans tenant éditeur.
