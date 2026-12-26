# Module 02 — Microsoft Entra ID en Infrastructure-as-Code (Terraform)

Ce module déploie l'environnement **Contoso Maroc** de façon reproductible, testable et auditable avec le provider officiel **`hashicorp/azuread` `~> 3.10.0`**.

## Ce que ce code corrige par rapport au ClickOps v1

- **Break-Glass garanti exclu par code** : un bloc `validation` bloque `terraform plan` si `enable_conditional_access = true` sans compte Break-Glass dans `excluded_users`.
- **Report-only par défaut** : `conditional_access_state = "enabledForReportingButNotEnforced"`.
- **OIDC moderne** : `single_page_application` (Auth Code + PKCE obligatoire), zéro Implicit Flow, permissions `openid`/`profile`/`email`/`User.Read` résolues dynamiquement via `data.azuread_service_principal.msgraph`.
- **Moindre privilège applicatif** : `app_role_assignment_required = true` et assignation explicite de `GG-IT`.
- **Zéro mot de passe en dur** : génération aléatoire (`random_password`) + `force_password_change = true`.
- **Gestion propre de la dérive RBAC** : `role_id` utilise `template_id` (exigé par `azuread` v3.x).

> **Précision schéma `azuread` v3.10** : dans `azuread_conditional_access_policy`, `included_applications` attend le **`client_id` (App ID)** de l'application cible (et non son `object_id`). C'est déjà configuré ainsi dans `conditional_access.tf`.

## Prérequis

- Terraform CLI ≥ 1.6 (`docs/installation-outils-windows.md`)
- Azure CLI authentifié (`az login --tenant <TENANT_ID>`)
- Compte / Service Principal avec droits adaptés (`User Administrator`, `Groups Administrator`, `Application Administrator`, `Privileged Role Administrator` si `manage_directory_roles = true`, `Conditional Access Administrator` si `enable_conditional_access = true`)

## Exécution

```powershell
cd 02-terraform-entra-iac
Copy-Item terraform.tfvars.example terraform.tfvars
# Éditer terraform.tfvars (ignoré par .gitignore)

terraform init
terraform fmt -check
terraform validate
terraform plan -out tfplan
terraform apply tfplan
```

## Sécurité du state (`.tfstate`)

- Le fichier `terraform.tfstate` contient les mots de passe initiaux générés par `random_password` : **ne jamais le commiter sur Git** (bloqué par `.gitignore`).
- En production : utiliser un backend distant chiffré avec verrouillage d'état (ex. **Azure Blob Storage** + Private Endpoint + RBAC) et **Workload Identity Federation / OIDC** (sans client secret permanent).

## Nettoyage

```powershell
terraform destroy
```

## Preuves d'exécution (`screenshots/`)

### Déploiement Terraform Entra ID (`azuread` v3.10)
![Terraform apply Entra ID](screenshots/01-terraform-entra-apply.png)

### Résultat dans le portail Microsoft Entra ID (11 groupes `GG-*` / `APP-*` et `CA-001` avec Break-Glass exclu)
![Groupes créés par Terraform](../01-entra-id-lab/lab-03-groupes-acces-applicatifs/screenshots/01-groups-list.png)
![Conditional Access Exclude Break-Glass](../01-entra-id-lab/lab-09-conditional-access/screenshots/01-ca001-exclude-breakglass.png)
