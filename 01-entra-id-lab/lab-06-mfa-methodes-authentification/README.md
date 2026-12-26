# LAB 06 — MFA, Number Matching et Passkeys (FIDO2)

## Objectif

Sécuriser l'authentification des utilisateurs et administrateurs en comparant les niveaux de résistance au phishing (**Microsoft Authenticator** vs **Passkey / FIDO2**) et en vérifiant les enregistrements **terminés** (et non simplement initiés).

## Hiérarchie de sécurité des méthodes MFA

| Méthode | Résistance au phishing (AiTM) | Usage cible |
|---|---|---|
| **Passkey (FIDO2) / Windows Hello** | ✅ Très élevée (phishing-resistant) | Comptes à privilèges, admins IAM, Break-Glass |
| **Microsoft Authenticator (Number Matching)** | ⚠️ Moyenne (protège contre MFA fatigue, vulnérable à AiTM proxy) | Utilisateurs standards |
| **SMS / Appel vocal** | ❌ Faible (SIM swapping, interception) | À désactiver dès que possible |

## Étapes

1. *Entra ID → Protection → Authentication methods → Policies* :
   - Activer **Microsoft Authenticator** (Number Matching activé par défaut + affichage nom app & localisation).
   - Activer **Passkey (FIDO2)** pour test (ou documenter les prérequis matériels).
   - Désactiver **SMS** et **Voice call** si non nécessaires.
2. Enregistrer **Microsoft Authenticator** sur le compte test `Ahmed Bennani` jusqu'au statut **Registered** (vérifier dans *User → Authentication methods*).
3. Se connecter en navigation privée : capturer l'écran de validation Number Matching (**sans QR code ni secret TOTP**).
4. Si disponible, tester l'enregistrement d'une **Passkey (FIDO2)** et bien **distinguer** dans les *Audit Logs* :
   - `User started security info registration` (début)
   - `User registered security info` (réussite confirmée !)
5. Contrôler le détail d'authentification dans *Sign-in Logs → Authentication details* (colonne `Result detail: MFA requirement satisfied by claim in the token` ou `MFA completed`).

## Captures réalisées (`screenshots/`)

### 1. Politiques d'authentification (Authenticator & Passkey FIDO2 activés, SMS & Voice désactivés)
![Politiques méthodes d'authentification](screenshots/01-auth-methods-policy.png)

### 2. Enregistrement Microsoft Authenticator (Ahmed Bennani)
![Configuration Authenticator](screenshots/02-ahmed-authenticator-setup.png)

### 3. Validation *Number Matching*
![Number Matching](screenshots/03-ahmed-number-matching.png)

### 4. Preuve dans *Sign-in Logs → Authentication Details* (`Succeeded: true`)
![Authentication Details Sign-in Logs](screenshots/04-signin-auth-details.png)
