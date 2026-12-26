# Guide des captures d'écran propres & anonymisées

Objectif : corriger **tous** les défauts visuels et de confidentialité constatés dans la v1 du portfolio avant toute publication GitHub.

## 1. Règles d'hygiène obligatoires (à vérifier avant chaque capture)

- [ ] **Désactiver tout overlay gaming** (MSI Afterburner, RivaTuner, PresentMon, GeForce Experience) — aucune métrique CPU/GPU/FPS dans les captures.
- [ ] Utiliser un **navigateur dédié propre** (profil lab sans favoris perso, zoom 100 %, résolution homogène 1920×1080 ou 1440×900).
- [ ] Configurer un **Company Branding sobre** pour Contoso Maroc (fond neutre, logo sobre, message `Support IT interne — ticket ServiceDesk`, jamais de fond voiture néon ni `911`).
- [ ] Utiliser une **langue d'interface cohérente** sur tout le portail (anglais ou français, pas un mélange).
- [ ] Enregistrer dans `screenshots/` (avec un `s`), en **minuscules kebab-case** et numérotation continue (`01-...`, `02-...`).
- [ ] **Stocker les captures brutes dans `raw-screenshots/`** (ignoré par Git) et ne copier dans `screenshots/` qu'après floutage.

## 2. Informations à flouter / masquer systématiquement

| Donnée sensible | Exemples d'écrans concernés | Action |
|---|---|---|
| **Adresses IP publiques** | Sign-in Logs, Audit Logs | Flouter (rectangle plein opaque, pas un surligneur transparent !) |
| **Tenant ID** (`Directory ID`, `tid`, URL) | Properties, App Registration, barre d'URL `login.microsoftonline.com/<tid>`, `jwt.ms` | Masquer intégralement |
| **Email personnel / contact technique** | Properties (`Technical contact`) | Utiliser un alias fictif ou masquer |
| **Vrais noms / prénoms** | Fil d'Ariane, coin haut droit, colonne `Initiated by` | Masquer ou n'utiliser que des comptes fictifs Contoso |
| **Object ID, Correlation ID, Session ID, `aio`, `sub`** | Détails de logs, JWT décodé | Masquer (optionnel mais recommandé sur un repo public) |
| **Client Secrets, QR codes MFA, codes TOTP, tokens** | Certificats, inscription MFA | **Ne jamais capturer** |

## 3. Captures critiques à refaire absolument (corrections v1 → v2)

| Lab | Capture | Ce qu'elle doit montrer exactement |
|---|---|---|
| LAB-01 | `03-breakglass-users.png` | Comptes **`LAB-BREAKGLASS-01`** (et `02`) créés avec nommage explicite |
| LAB-01 | `04-tenant-properties-hardened.png` | *Access management for Azure resources* = **`No`**, Security Defaults activé (Tenant ID et contact masqués) |
| LAB-06 | `02-ahmed-mfa-method-registered.png` | Méthode enregistrée **terminée** (*Authentication methods* de l'utilisateur), pas seulement `started` |
| LAB-08 | `04-authentication-redirect-uri.png` | Lame Entra ID **Authentication** (Redirect URI + plateforme Web/SPA, sans Implicit Flow) |
| LAB-08 | `05-oidc-pkce-token-decoded.png` | JWT décodé (redacted) issu d'un flux **Authorization Code + PKCE** |
| LAB-09 | `01-ca001-exclude-breakglass.png` | Onglet **`Exclude`** ouvert montrant **`LAB-BREAKGLASS-01` exclu** (pas `Include` !) |
| LAB-09 | `04-report-only-tab.png` | Onglet **`Report-only`** ouvert dans Sign-in Logs (pas l'onglet `Conditional Access`) |
| LAB-11 | `02-incident-group-missing.png` | Capture manquante en v1 : erreur d'accès liée au groupe absent + résolution |
| LAB-11 | `06-incident-app-sso.png` | Capture manquante en v1 : erreur d'assignation Enterprise App / SSO + résolution |
| LAB-12 | `07-jean-audit-logs.png` | Vrais **Audit Logs** (création, groupes, désactivation) — distincts des **Sign-in Logs** (`08`) |
| Terraform | `01-terraform-plan.png` | Sortie `terraform plan` propre (sans Tenant ID / secrets) |
| ForgeRock | `01-openam-opendj-up.png` | `docker compose ps` + console OpenAM + requête `ldapsearch` Contoso Maroc |
