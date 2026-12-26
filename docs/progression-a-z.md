# Suivi de réalisation — De A à Z

Tableau de bord d'exécution réelle du laboratoire **Contoso Maroc IAM Modernization Lab** (abonnement Azure gratuit 200 $).

| Phase | Action | Preuve / livrable attendu | Statut |
|---|---|---|---|
| **Phase 0** | Compte Azure gratuit (200 $) créé | Accès `portal.azure.com` & `entra.microsoft.com` | `[x]` Fait |
| **Phase 1** | Outils installés (`az`, `Microsoft.Graph`, `Docker Desktop`) + alerte budget `5 $` + `LAB-BREAKGLASS-01` | Alerte budget active + `az account show` + compte BG créé | `[x]` Fait (Entra & `az` OK) |
| **Phase 2** | Module `02-terraform-entra-iac` (`enable_conditional_access = false`) | `terraform plan/apply` OK (54 ajoutés : 8 users, 11 groupes, 3 rôles, app SPA) | `[x]` Fait |
| **Phase 3** | Module `06-terraform-azure-architecture` (VNet, NSG, Key Vault RBAC, LAW, MI, Storage) | `terraform plan/apply` OK dans `francecentral` (après enregistrement des 6 Resource Providers) | `[x]` Fait |
| **Phase 4** | Scripts PowerShell Microsoft Graph (`05-automation-scripts`) | `01` (8 `[EXISTE]` + Jean Dupont créé/`GG-IT`), `02` (`0` anomalie, `5` rôles), `04` (offboarding + preuve JSON + garde-fou BG) | `[x]` Fait |
| **Phase 5** | Entra ID P1/P2 (essai) : PIM, MFA/Passkey, SSPR, OIDC PKCE, Conditional Access (`Report-only` + `BG exclu`) | P2 actif, `usage_location="MA"` en IaC, `CA-001`/`CA-002` Report-only, PIM Eligible, MFA/SSPR, OIDC PKCE & onglet `Report-only` validés | `[x]` Fait |
| **Phase 6** | Troubleshooting IAM (6 incidents complets) + Projet final End-to-End | `50057`, `AADSTS50105`, `401` RBAC/PIM, MFA refusé, `53003` CA, `AADSTS50011` SSO + Audit Logs Jean | `[x]` Fait |
| **Phase 7** | ForgeRock / Open Identity Platform (`OpenDJ` + `OpenAM` Docker) | `docker compose ps` (`healthy`) + import LDIF + `ldapsearch` (8 users) + OpenAM Data Store & client OIDC | `[x]` Fait |
| **Phase 8** | SailPoint ISC Blueprint + Simulateur Node.js / SCIM 2.0 | `node --test` (2/2 ✅) + `run-demo.js` + cycle HTTP SCIM 2.0 live (`POST`→`GET`→`PATCH`→`DELETE`) | `[x]` Fait |
| **Phase 9** | Audit confidentialité, organisation de 46 captures & finition GitHub | 46 captures anonymisées intégrées dans tous les README + dépôt Git prêt | `[x]` Fait |
