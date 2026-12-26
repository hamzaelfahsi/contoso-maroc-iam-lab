# LAB 08 — App Registration, Enterprise App et OIDC (Authorization Code + PKCE)

## Objectif

Déclarer l'application **Contoso IAM Portal** dans Microsoft Entra ID, comprendre la distinction **App Registration / Service Principal / Enterprise Application**, configurer proprement les permissions Graph et valider une authentification **OpenID Connect moderne (`Authorization Code + PKCE`)** — **en remplaçant l'ancien Implicit Flow (`response_type=id_token`) utilisé en v1**.

## Distinction clé

```mermaid
flowchart LR
    AR["App Registration (définition : Client ID, Redirect URI, API permissions)"] -->|"instancie dans le tenant"| SP["Service Principal / Enterprise Application (assignation users/groupes, SSO, Conditional Access)"]
```

## Pourquoi abandonner `response_type=id_token` (Implicit Flow) ?

En v1, le test utilisait :
```text
.../oauth2/v2.0/authorize?client_id=<CLIENT_ID>&response_type=id_token&redirect_uri=https://jwt.ms&scope=openid%20profile%20email&nonce=12345
```
**Problèmes en production** :
1. L'Implicit Flow expose le jeton dans le fragment d'URL (historique navigateur, logs proxy, extensions) — **déprécié par la RFC 9700**.
2. Un `nonce` statique (`12345`) annule la protection contre les attaques par rejeu.
3. `https://jwt.ms` sert uniquement au diagnostic de laboratoire, **jamais** comme Redirect URI de production.

## Configuration correcte (v2)

1. Créer l'App Registration **Contoso IAM Portal** (ou via `02-terraform-entra-iac/applications.tf`) :
   - *Supported account types* : **Single tenant** (`My organization only`).
   - *Platform* : **Single-page application (SPA)** ou **Web** selon l'architecture (pour un client SPA sans secret client : plateforme `SPA` avec **PKCE obligatoire**).
   - *Redirect URI* (lab) : `http://localhost:3000/callback` (en prod : strictement `https://...`).
   - **Ne PAS cocher** *Implicit grant and hybrid flows* (`ID tokens` / `Access tokens`).
2. Déclarer explicitement **toutes** les permissions déléguées dans *Configured permissions* (évite l'avertissement *Other permissions granted* constaté en v1) :
   - `Microsoft Graph → openid`
   - `Microsoft Graph → profile`
   - `Microsoft Graph → email`
   - `Microsoft Graph → User.Read`
3. Dans **Enterprise Applications → Contoso IAM Portal → Properties**, activer **`Assignment required = Yes`** puis assigner uniquement `GG-IT` / `APP-Cloud-Admins` (moindre privilège applicatif !).
4. Générer un `code_verifier` et son `code_challenge` (`S256`) + un `state` et un `nonce` **aléatoires** pour construire l'URL `response_type=code` (voir schéma détaillé dans [../../docs/architecture-globale.md](../../docs/architecture-globale.md)).

### Modèle d'URL propre (avec placeholders — aucun ID réel dans Git !)

```text
https://login.microsoftonline.com/<TENANT_ID>/oauth2/v2.0/authorize
  ?client_id=<CLIENT_ID>
  &response_type=code
  &redirect_uri=http%3A%2F%2Flocalhost%3A3000%2Fcallback
  &response_mode=query
  &scope=openid%20profile%20email%20User.Read
  &state=<RANDOM_STATE>
  &nonce=<RANDOM_NONCE>
  &code_challenge=<BASE64URL_SHA256_VERIFIER>
  &code_challenge_method=S256
```

## Captures réalisées (`screenshots/`)

### 1. Lame *Authentication* (SPA — `Authorization Code + PKCE`, aucun Implicit Flow)
![Lame Authentication SPA PKCE](screenshots/01-authentication-spa-pkce.png)

### 2. Permissions Graph déclarées et consentement administrateur accordé
![Permissions API Graph](screenshots/02-api-permissions-configured.png)

### 3. Moindre privilège applicatif (*Enterprise App → GG-IT*)
![Assignation Enterprise Application](screenshots/03-enterprise-app-assignment.png)
