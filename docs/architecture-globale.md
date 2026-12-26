# Architecture globale — Contoso Maroc IAM Lab

## 1. Cycle de vie des identités (JML)

```mermaid
flowchart TD
    HR["Source RH (CSV autoritatif)"] --> AGG["Agrégation & Corrélation (employeeId)"]
    AGG --> LC{"État du cycle de vie"}
    LC -->|"Joiner"| J["Créer compte + attributs + groupes + accès de base"]
    LC -->|"Mover"| M["Recalculer droits + retirer anciens groupes + ajouter nouveaux"]
    LC -->|"Leaver"| L["Désactiver compte + révoquer sessions + retirer groupes"]
    J --> SOD["Contrôle SoD (séparation des tâches)"]
    M --> SOD
    SOD -->|"Conflit détecté"| REV["Alerte / revue / révocation"]
    SOD -->|"Conforme"| PROV["Provisioning Entra ID / OpenDJ / SCIM 2.0"]
    L --> AUDIT["Preuve JSON & Audit Logs"]
    PROV --> AUDIT
```

---

## 2. Flux OAuth 2.0 + OpenID Connect (Authorization Code + PKCE)

Pourquoi ce flux remplace l'ancien **Implicit Flow** (`response_type=id_token`) : aucun jeton ne transite dans l'URL du navigateur et `code_verifier` / `code_challenge` empêchent l'interception du code d'autorisation.

```mermaid
sequenceDiagram
    participant U as Utilisateur
    participant App as Contoso IAM Portal (Client)
    participant IdP as Entra ID ou OpenAM (Auth Server)
    participant API as Microsoft Graph / API

    U->>App: Clique sur Se connecter
    App->>App: Génère state, nonce, code_verifier et code_challenge (S256)
    App->>IdP: GET /authorize (response_type=code, scope=openid profile email, state, nonce, code_challenge)
    IdP->>U: Authentification + MFA / Conditional Access
    IdP-->>App: Redirect URI avec authorization_code et state
    App->>App: Vérifie state
    App->>IdP: POST /token (code, code_verifier, client_id)
    IdP-->>App: ID Token + Access Token (+ Refresh Token si autorisé)
    App->>App: Valide signature JWT, iss, aud, exp et nonce
    App->>API: Appel API avec Authorization Bearer Access Token
    API-->>App: Données profil utilisateur
```

---

## 3. Flux SAML 2.0 (SP-initiated SSO)

Utilisé pour la majorité des applications d'entreprise legacy/SaaS intégrées avec Entra ID ou OpenAM.

```mermaid
sequenceDiagram
    participant U as Utilisateur
    participant SP as Application (Service Provider)
    participant IdP as IdP (Entra ID / OpenAM)

    U->>SP: Accès à l'application
    SP-->>U: Redirection avec AuthnRequest XML
    U->>IdP: Soumet AuthnRequest
    IdP->>U: Authentification + MFA + CA
    IdP-->>U: Assertion SAML XML signée (POST)
    U->>SP: Envoie Assertion vers ACS URL
    SP->>SP: Valide signature, certificat, Issuer, Audience, horodatage et InResponseTo
    SP-->>U: Session applicative ouverte
```

---

## 4. Arbre de décision — Dépannage IAM

```mermaid
flowchart TD
    START["Incident d'accès utilisateur"] --> A{"Compte actif ?"}
    A -->|"Non (erreur 50057)"| A1["Vérifier événement RH / réactiver si légitime"]
    A -->|"Oui"| B{"Appartenance aux groupes OK ?"}
    B -->|"Non"| B1["Corriger groupe source / vérifier règle dynamique"]
    B -->|"Oui"| C{"Rôle RBAC / PIM requis ?"}
    C -->|"Manquant (401)"| C1["Attribuer en éligible PIM ou moindre privilège"]
    C -->|"OK"| D{"Méthode MFA enregistrée et validée ?"}
    D -->|"Non / refusée"| D1["Réenregistrer Authenticator / Passkey et contrôler logs"]
    D -->|"OK"| E{"Bloqué par Conditional Access (53003) ?"}
    E -->|"Oui"| E1["Analyser onglet CA + Report-only + What If"]
    E -->|"Non"| F["Vérifier Enterprise App, assignation, Redirect URI / SAML ACS"]
    A1 --> LOGS["Valider dans Sign-in Logs & Audit Logs (Correlation ID)"]
    B1 --> LOGS
    C1 --> LOGS
    D1 --> LOGS
    E1 --> LOGS
    F --> LOGS
```
