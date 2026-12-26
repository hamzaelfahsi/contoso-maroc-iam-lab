# Module 01 — Microsoft Entra ID Lab (v2 corrigée)

Parcours pratique de **12 laboratoires** reproduisant l'administration IAM de **Contoso Maroc**. Cette version v2 corrige tous les écarts techniques et de sécurité relevés lors de l'audit de la v1 :

- `LAB-BREAKGLASS-01` (et `02` recommandé) **explicitement exclu** de Conditional Access (jamais inclus).
- *Access management for Azure resources* repassé à **`No`**.
- **PIM** (Privileged Identity Management) intégré et documenté dans le LAB-05.
- **Passkey / FIDO2** distinguée de Microsoft Authenticator dans le LAB-06.
- **Authorization Code + PKCE** documenté à la place de l'Implicit Flow (`response_type=id_token`) dans le LAB-08.
- Onglet **`Report-only`** vs `Conditional Access` clarifié (LAB-09) et **Audit Logs** vs **Sign-in Logs** séparés (LAB-10 et LAB-12).
- Les **6 incidents** de dépannage sont documentés avec procédures de remédiation et modèles de runbooks (LAB-11).
- Checklist de captures anonymisées dans [../docs/guide-captures-anonymisees.md](../docs/guide-captures-anonymisees.md).

## Parcours

| Lab | Thème | Licence | Lien IaC / Script | Statut |
|---|---|---|---|---|
| [01](lab-01-baseline-securite-tenant/README.md) | Baseline sécurité du tenant & Break-Glass | Free | [terraform](../02-terraform-entra-iac/README.md) | `[x]` Réalisé & validé |
| [02](lab-02-provisioning-utilisateurs/README.md) | Provisioning des utilisateurs (attributs + `employeeId`) | Free | `users.tf` / `01-jml-onboarding.ps1` | `[x]` Réalisé & validé |
| [03](lab-03-groupes-acces-applicatifs/README.md) | Groupes organisationnels & d'accès applicatifs | Free / P1* | `groups.tf` | `[x]` Réalisé & validé |
| [04](lab-04-cycle-vie-jml/README.md) | Cycle de vie JML (Joiner / Mover / Leaver + révocation) | Free / P2* | `01-jml-onboarding.ps1` / `04-jml-leaver-offboarding.ps1` | `[x]` Réalisé & validé |
| [05](lab-05-rbac-et-pim/README.md) | RBAC, privilèges excessifs & **PIM** | Free / P2 (PIM) | `roles.tf` / `02-audit-iam-posture.ps1` | `[x]` Réalisé & validé |
| [06](lab-06-mfa-methodes-authentification/README.md) | MFA, Number Matching & Passkeys (FIDO2) | Free / P1* | `02-audit-iam-posture.ps1` | `[x]` Réalisé & validé |
| [07](lab-07-sspr-libre-service/README.md) | SSPR (Self-Service Password Reset) ciblé `GG-IT` | Free / P1 | Portail | `[x]` Réalisé & validé |
| [08](lab-08-app-registration-oidc-pkce/README.md) | App Registration, Enterprise App & **OIDC PKCE** | Free | `applications.tf` | `[x]` Réalisé & validé |
| [09](lab-09-conditional-access/README.md) | Conditional Access (Exclude BG, What If, Report-only) | **P1/P2** | `conditional_access.tf` / `03-backup-conditional-access.ps1` | `[x]` Réalisé & validé |
| [10](lab-10-audit-et-signin-logs/README.md) | Audit Logs, Sign-in Logs, Provisioning Logs & KQL | Free / P1* | `02-audit-iam-posture.ps1` | `[x]` Réalisé & validé |
| [11](lab-11-troubleshooting-iam/README.md) | Dépannage IAM (6 scénarios complets + runbooks) | Free / P1 | `docs/architecture-globale.md` | `[x]` Réalisé & validé |
| [12](lab-12-projet-final-end-to-end/README.md) | Projet final End-to-End (Jean Dupont — exécution dédiée) | P1/P2 | Tous modules | `[x]` Réalisé & validé |

*\*Dynamic Groups (P1), Lifecycle Workflows (Governance/P2), Authentication Strengths / CA (P1), rétention étendue des logs (Log Analytics / P1+).*

Toutes les preuves anonymisées sont intégrées directement dans chaque sous-lab (`screenshots/`).
