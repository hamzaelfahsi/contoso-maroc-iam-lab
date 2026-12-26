# Comparatif d'architecture : Entra ID vs SailPoint ISC vs ForgeRock (Ping Identity)

Ce tableau synthétise le **rôle réel** de chaque plateforme dans une architecture IAM d'entreprise moderne.

| Critère | Microsoft Entra ID | SailPoint Identity Security Cloud (ISC) | ForgeRock / Ping Identity (AM, IDM, DS) |
|---|---|---|---|
| **Positionnement principal** | IdP cloud & Access Management (Microsoft 365 / Azure / SaaS) | **IGA** (Identity Governance & Administration) | Plateforme IAM complète modulaire (CIAM, workforce complexe, on-prem / hybride / cloud) |
| **Authentification & SSO** | Natif (OIDC, OAuth 2.0, SAML 2.0, MFA, Passkeys) | S'appuie généralement sur un IdP externe (ex. Entra ID, Ping/Okta) | Très fort via **AM** (arbres d'authentification / Journeys, OIDC, OAuth 2.0, SAML 2.0) |
| **Annuaire d'identités** | Annuaire cloud managé (+ hybride via Entra Connect / Cloud Sync) | Métadonnées d'identités corrélées (ne remplace pas l'annuaire cible) | **DS** (annuaire LDAPv3 très haute performance) |
| **Gouvernance (IGA) & SoD** | Entra ID Governance (Access Reviews, Entitlement Mgmt, Lifecycle Workflows — licences P2 / Governance) | **Cœur de métier** : agrégation, corrélation, *roles*, campagnes de certification, **SoD** avancé, connecteurs larges | Provisioning & workflows via **IDM** (gouvernance moins spécialisée que SailPoint sans brique IGA tierce) |
| **Provisioning & SCIM** | Provisioning SaaS natif (SCIM 2.0), HR-driven (Workday/SuccessFactors) | Très large catalogue de connecteurs SaaS, AD, LDAP, bases SQL, mainframes, ERP | **IDM** : connecteurs OpenICF, synchro bidirectionnelle, REST, SCIM |
| **Modèle de déploiement** | 100 % SaaS Microsoft | 100 % SaaS (ISC) ou self-hosted (IdentityIQ) | Self-hosted / Kubernetes (ForgeOps) / SaaS (PingOne AIC) |
| **Approche lab gratuit** | Tenant gratuit + essai P1/P2 | Aucun essai self-service (programme Ambassador 400 pts) | Stack communautaire **Open Identity Platform** (OpenDJ, OpenAM, OpenIDM) en Docker |

## Comment ils travaillent ensemble en entreprise

1. **Source RH** (Workday, SAP SuccessFactors, fichier autoritatif) → envoie les événements Joiner / Mover / Leaver à **SailPoint ISC**.
2. **SailPoint ISC** calcule les rôles métier, vérifie les conflits **SoD**, orchestre les approbations/certifications et déclenche le provisioning.
3. **Entra ID** (ou **ForgeRock / PingAM + DS** pour un contexte CIAM / multi-cloud / on-prem strict) gère l'authentification MFA/Passkey, le **Conditional Access**, le SSO OIDC/SAML et les sessions.
4. **Les logs** (Audit, Sign-in, Provisioning) sont centralisés vers un SIEM (ex. Microsoft Sentinel) pour détection et conformité.
