# LAB 11 — Dépannage IAM (6 scénarios complets & Runbooks)

## Objectif

Reproduire et résoudre **6 incidents IAM réels** en suivant l'arbre de décision de [../../docs/architecture-globale.md](../../docs/architecture-globale.md), avec une **preuve par scénario** (aucun incident sans capture).

## Catalogue des 6 incidents

| # | Incident | Symptôme / Code | Couche IAM | Vérification principale | Remédiation moindre privilège |
|---|---|---|---|---|---|
| 01 | **Compte désactivé** | Erreur **`50057`** (*user account is disabled*) | Identité | Propriété `Account enabled` + *Sign-in Logs* | Vérifier statut RH ; réactiver seulement si légitime |
| 02 | **Groupe manquant** | Accès refusé à l'application cible | Autorisation (GBAC) | Appartenances `GG-*` / `APP-*` + règle dynamique | Ajouter au groupe requis (pas d'accès direct non gouverné) |
| 03 | **Rôle RBAC / PIM absent** | Erreur **`401`** (*Vous n'avez pas accès*) | Autorisation (RBAC/PIM) | *Assigned roles* + *PIM eligible* | Activer ou restaurer le rôle éligible minimal |
| 04 | **Échec MFA** | *Demande refusée* / méthode absente | Authentification | *Authentication methods* + *Sign-in Logs → Auth details* | Vérifier verrouillage / réenregistrer Authenticator ou Passkey |
| 05 | **Blocage Conditional Access** | Erreur **`53003`** (*blocked by CA policy*) | Contexte / Décision | *Sign-in Logs → CA* + *What If* | Corriger condition/exclusion cible (jamais désactiver toute la policy sans validation) |
| 06 | **App / SSO mal configuré** | Échec `AADSTS50105` (non assigné) ou Redirect URI invalide | Fédération / App | *Enterprise App → Users & groups* + *App Reg → Authentication* | Assigner le groupe requis ou corriger l'URI exacte HTTPS |

## Modèle de Runbook opérationnel

Pour chaque incident, documenter :
1. **Qualification** : utilisateur, application, heure UTC, population impactée (1 user vs global).
2. **Preuves collectées** : `Correlation ID`, `Request ID`, code d'erreur `AADSTS`, statut CA/MFA.
3. **Cause racine** : lien exact entre l'observation et la couche IAM concernée.
4. **Action de remédiation** : changement minimal, traçable et validé (jamais de contournement par `Global Admin`).
5. **Validation post-correction** : test réel utilisateur + vérification de la nouvelle entrée *Sign-in Logs*.
6. **Prévention** : règle dynamique, script d'audit, monitoring ou documentation mise à jour.

## Captures réalisées (`screenshots/`) — 6 incidents sur 6

### Incident 01 — Compte désactivé (`50057`)
![Incident 01 - 50057](screenshots/01-incident-disabled-50057.png)

### Incident 02 — Groupe manquant / non assigné à l'application (`AADSTS50105`)
![Incident 02 - AADSTS50105](screenshots/02-incident-group-aadsts50105.png)

### Incident 03 — Rôle RBAC / PIM non activé (`401`)
![Incident 03 - RBAC 401](screenshots/03-incident-rbac-401.png)

### Incident 04 — Échec MFA (*Demande refusée*)
![Incident 04 - MFA refusée](screenshots/04-incident-mfa-denied.png)

### Incident 05 — Blocage Conditional Access (`53003`)
![Incident 05 - CA 53003](screenshots/05-incident-ca-53003.png)

### Incident 06 — Redirect URI SSO invalide (`AADSTS50011`)
![Incident 06 - AADSTS50011](screenshots/06-incident-sso-aadsts50011.png)
