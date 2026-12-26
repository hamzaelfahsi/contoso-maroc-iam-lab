# Module 03 — ForgeRock / Open Identity Platform (Docker local)

## Transparence licences & versions

**ForgeRock** a été racheté par **Ping Identity** (PingAM / PingIDM / PingDS). Les binaires commerciaux officiels et `forgeops` nécessitent un compte/licence Ping Identity.

Ce lab utilise donc les **forks open-source maintenus par la communauté Open Identity Platform** (licence CDDL) :
- **`openidentityplatform/opendj`** (équivalent **DS** — annuaire LDAPv3)
- **`openidentityplatform/openam`** (équivalent **AM** — SSO, OAuth 2.0, OIDC, SAML 2.0)

> **Rôle d'OpenIDM** (provisioning / réconciliation bidirectionnelle) : documenté conceptuellement en lien avec le module `04-sailpoint-iga-blueprint` (SCIM 2.0 & API REST). Il peut être ajouté en conteneur dédié si nécessaire.

## Architecture locale

```mermaid
flowchart LR
    U["Navigateur (openam.contosomaroc.local:8080)"] --> AM["OpenAM (SSO / OIDC PKCE / SAML 2.0)"]
    AM -->|"LDAPv3 :1389 (réseau iam-net)"| DJ["OpenDJ (dc=contosomaroc,dc=lab)"]
    LDIF["ldif/01-contoso-maroc.ldif"] -->|"ldapmodify"| DJ
```

> Les ports sont exposés uniquement sur **`127.0.0.1`** (jamais accessibles depuis l'extérieur du poste).

## Prérequis

- **Docker Desktop** installé et démarré (`docs/installation-outils-windows.md`)
- ≥ 8 Go de RAM disponibles

## 1. Configurer la résolution de nom locale (`hosts`)

OpenAM exige un **FQDN** (pas `localhost`) pour émettre ses cookies de session. Ajouter cette ligne dans `C:\Windows\System32\drivers\etc\hosts` (PowerShell **Administrateur**) :

```powershell
Add-Content -Path "$env:WINDIR\System32\drivers\etc\hosts" -Value "`n127.0.0.1 openam.contosomaroc.local opendj.contosomaroc.local"
```

## 2. Démarrer la stack

```powershell
cd 03-forgerock-community-docker
Copy-Item .env.example .env
# Modifier OPENDJ_ROOT_PASSWORD dans .env (jamais commité)

docker compose up -d
docker compose ps
docker compose logs -f opendj
```

## 3. Importer l'annuaire Contoso Maroc (LDIF)

```powershell
# Remplacer <VOTRE_MDP_OPENDJ> par la valeur définie dans .env
docker exec -it contoso-opendj /opt/opendj/bin/ldapmodify `
  --hostname 127.0.0.1 --port 1389 `
  --bindDN "cn=Directory Manager" `
  --bindPassword "<VOTRE_MDP_OPENDJ>" `
  --defaultAdd --filename /ldif/01-contoso-maroc.ldif
```

Vérifier l'import avec `ldapsearch` :

```powershell
docker exec -it contoso-opendj /opt/opendj/bin/ldapsearch `
  --hostname 127.0.0.1 --port 1389 `
  --baseDN "ou=people,dc=contosomaroc,dc=lab" "(objectClass=inetOrgPerson)" uid mail employeeNumber
```

Définir un mot de passe de test pour `ahmed.bennani` (sans jamais l'écrire dans le dépôt) :

```powershell
docker exec -it contoso-opendj /opt/opendj/bin/ldappasswd `
  --hostname 127.0.0.1 --port 1389 `
  --authzID "dn:uid=ahmed.bennani,ou=people,dc=contosomaroc,dc=lab" `
  --bindDN "cn=Directory Manager" `
  --bindPassword "<VOTRE_MDP_OPENDJ>" `
  --newPassword "<MDP_TEST_AHMED>"
```

## 4. Configurer OpenAM (`http://openam.contosomaroc.local:8080/openam`)

1. Sélectionner **Default Configuration** (configuration rapide de lab) et définir le mot de passe `amAdmin`.
2. **Connecter le Data Store OpenDJ** : *Realms → Top Level Realm → Data Stores → Add Data Store (OpenDJ)* :
   - LDAP Server : `opendj:1389` (nom du service Docker sur `iam-net`)
   - Bind DN : `cn=Directory Manager`
   - Base DN : `dc=contosomaroc,dc=lab`
   - Vérifier que les 8 utilisateurs (`ahmed.bennani` … `omar.mansouri`) apparaissent sous *Identities*.
3. **Créer un client OAuth 2.0 / OIDC (Authorization Code + PKCE)** :
   - *Services → OAuth2 Provider* (activer si nécessaire)
   - *Applications → OAuth 2.0 → Clients → Add Client* :
     - Client ID : `contoso-iam-portal`
     - Redirection URI : `http://localhost:3000/callback`
     - Scopes : `openid`, `profile`, `email`
     - Grant types : **`Authorization Code`** (exiger **PKCE S256**, ne pas activer `Implicit`).
4. *(Exercice fédération bonus)* : configurer OpenAM en **IdP SAML 2.0** et exporter le fichier de métadonnées XML pour comprendre concrètement *Entity ID*, *ACS URL*, *certificat de signature* et *NameID*.

## 5. Arrêt & nettoyage

```powershell
docker compose down
# Ajouter -v ou supprimer persistence/ pour repartir d'une instance vierge
```

## Captures réalisées (`screenshots/`)

### 1. Conteneurs Docker OpenDJ + OpenAM (`healthy`, ports `127.0.0.1` uniquement)
![Docker Compose Up](screenshots/01-docker-compose-up.png)

### 2. Import LDIF validé par `ldapsearch` (8 identités Contoso Maroc)
![OpenDJ ldapsearch](screenshots/02-opendj-ldapsearch.png)

### 3. Utilisateurs Contoso Maroc visibles dans OpenAM (`Data Store OpenDJ`)
![OpenAM Identities](screenshots/03-openam-datastore-users.png)

### 4. Client OAuth 2.0 / OpenID Connect `contoso-iam-portal` (`Public`, `openid/profile/email`)
![OpenAM OIDC Client](screenshots/04-openam-oidc-client.png)
