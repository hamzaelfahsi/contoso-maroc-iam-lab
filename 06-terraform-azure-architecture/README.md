# Module 06 — Architecture Azure modulaire en Terraform (Zero Trust & IAM)

Ce module complète [02-terraform-entra-iac](../02-terraform-entra-iac/README.md) (couche **Identités Entra ID**) en déployant l'**architecture Azure sous-jacente** sous forme de **3 modules Terraform réutilisables** (`hashicorp/azurerm` `~> 5.16.0` + `hashicorp/azuread` `~> 3.10.0`).

> **Prérequis distinct** : contrairement au module 02 (tenant Entra ID gratuit seul), ce module exige un **abonnement Azure actif** (`subscription_id`). Pensez à exécuter `terraform destroy` après vos captures/tests pour éviter toute consommation inutile.

## Architecture déployée

```mermaid
flowchart TB
    subgraph ENTRA["Couche Identités (module 02 — Entra ID)"]
        GGM["GG-Management"]
        GGI["GG-IT-IAM"]
        LOGS["Audit / Sign-in / Provisioning Logs (P1/P2)"]
    end

    subgraph RG["Resource Group (rg-contoso-iam-lab-westeurope)"]
        subgraph NET["Module network (VNet 10.20.0.0/16)"]
            SAPP["snet-app (10.20.1.0/24) + NSG Deny Internet Inbound"]
            SPE["snet-private-endpoints (10.20.2.0/24)"]
        end

        subgraph SEC["Module security-logging"]
            MI["User-Assigned Managed Identity (sans secret)"]
            KV["Key Vault (Azure RBAC uniquement)"]
            LAW["Log Analytics Workspace (rétention 30j+)"]
            ST["Storage Account (TLS 1.2+, HTTPS, sans clé partagée)"]
        end
    end

    GGM -->|"Azure RBAC : Reader"| RG
    GGI -->|"Azure RBAC : Monitoring Reader"| LAW
    MI -->|"Azure RBAC : Key Vault Secrets User"| KV
    KV -->|"Diagnostic Settings : AuditEvent"| LAW
    LOGS -.->|"Si enable_entra_diagnostic_settings = true"| LAW
```

## Décisions d'architecture & sécurité démontrées

| Composant | Bonne pratique appliquée | Bénéfice sécurité & architecture |
|---|---|---|
| **Modularisation** | 3 modules dédiés (`network`, `security-logging`, `iam-rbac`) | Code lisible, réutilisable par environnement (`lab` / `dev` / `prod`). |
| **Key Vault** | `rbac_authorization_enabled = true` | Remplace les anciennes *Access Policies* par **Azure RBAC** unifié. |
| **Storage Account** | `min_tls_version = "TLS1_2"`, `https_traffic_only_enabled = true`, `allow_nested_items_to_be_public = false`, `shared_access_key_enabled = false` | Supprime les clés d'accès partagées statiques au profit de l'authentification Entra ID. |
| **Identité non humaine** | `azurerm_user_assigned_identity` + rôle `Key Vault Secrets User` | Évite tout *client secret* codé en dur pour les workloads. |
| **Réseau Zero Trust** | Sous-réseau `snet-private-endpoints` dédié + NSG bloquant le trafic entrant Internet | Segmentation réseau prête pour Private Endpoints. |
| **Centralisation SIEM** | `Log Analytics Workspace` + `Diagnostic Settings` (Key Vault et Entra ID en option) | Prépare l'ingestion KQL / Microsoft Sentinel. |
| **Pont Identité ↔ Cloud** | `data "azuread_group"` → `azurerm_role_assignment` | Connecte directement la gouvernance Entra ID (`GG-IT-IAM`, `GG-Management`) aux ressources Azure. |

## Prérequis

- Terraform CLI ≥ 1.6
- Azure CLI authentifié sur votre **abonnement Azure** :
  ```powershell
  az login --tenant "<TENANT_ID>"
  az account set --subscription "<SUBSCRIPTION_ID>"
  az account show
  ```
- Module `02-terraform-entra-iac` déjà déployé (ou passer `enable_azure_rbac_bindings = false` pour tester l'infra Azure seule).

## Exécution

```powershell
cd 06-terraform-azure-architecture
Copy-Item terraform.tfvars.example terraform.tfvars
# Éditer subscription_id et tenant_id (terraform.tfvars est ignoré par .gitignore)

terraform init
terraform fmt -check -recursive
terraform validate
terraform plan -out tfplan
terraform apply tfplan
```

## Note coûts & nettoyage

- **Resource Group, VNet, Subnets, NSG, Managed Identity et attributions RBAC** ne génèrent pas de coût fixe mensuel.
- **Log Analytics** et **Key Vault** facturent à l'usage (avec franchise mensuelle gratuite standard sur Log Analytics) — vérifiez toujours votre abonnement et vos alertes budgétaires Azure.
- Pour supprimer proprement toutes les ressources après le lab :

```powershell
terraform destroy
```

*(En lab, `purge_protection_enabled = false` sur Key Vault et `purge_soft_delete_on_destroy = true` facilitent la destruction complète. **En production**, activer `purge_protection_enabled = true` et `prevent_deletion_if_contains_resources = true`.)*

## Dépannage réel rencontré (abonnement Azure Free Trial)

1. **`RequestDisallowedByAzure / locationineligible` sur `westeurope`** : certains nouveaux abonnements gratuits ne peuvent pas déployer dans `westeurope`. **Correction** : définir `location = "francecentral"` (ou `spaincentral` / `swedencentral`) dans `terraform.tfvars`.
2. **`MissingSubscriptionRegistration`** : sur un abonnement neuf, enregistrer manuellement les 6 Resource Providers avant `terraform apply` :

```powershell
foreach ($p in @("Microsoft.Network","Microsoft.OperationalInsights","Microsoft.ManagedIdentity","Microsoft.KeyVault","Microsoft.Storage","Microsoft.Insights")) {
  az provider register --namespace $p --wait
}
```

## Captures réalisées (`screenshots/`)

### 1. Déploiement Terraform (`Apply complete!`) dans `francecentral`
![Terraform apply Azure](screenshots/01-terraform-azure-apply.png)

### 2. Resource Group `rg-contoso-iam-lab-francecentral` (6 ressources Zero Trust)
![Resource Group Overview](screenshots/02-rg-overview.png)

### 3. Key Vault en mode `Azure RBAC` (aucune Access Policy legacy)
![Key Vault RBAC](screenshots/03-keyvault-rbac.png)

### 4. Pont Entra ID ↔ Azure RBAC (`GG-Management` → `Lecteur`)
![Azure RBAC Entra Group](screenshots/04-azure-rbac-entra.png)

### 5. Règles NSG Zero Trust (`AllowHttpsFromVnet` + `DenyAllInternetInbound`)
![NSG Inbound Rules](screenshots/05-nsg-rules.png)
