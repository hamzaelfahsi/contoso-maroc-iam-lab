variable "subscription_id" {
  description = "ID de l'abonnement Azure cible (passé via terraform.tfvars, jamais commité)."
  type        = string
}

variable "tenant_id" {
  description = "ID du locataire Microsoft Entra ID associé à l'abonnement (jamais commité)."
  type        = string
}

variable "project_prefix" {
  description = "Préfixe de nommage des ressources Azure."
  type        = string
  default     = "contoso-iam"
}

variable "environment" {
  description = "Environnement cible (ex. lab, dev, prod)."
  type        = string
  default     = "lab"

  validation {
    condition     = contains(["lab", "dev", "prod"], var.environment)
    error_message = "Valeurs autorisées : lab, dev, prod."
  }
}

variable "location" {
  description = "Région Azure de déploiement."
  type        = string
  default     = "westeurope"
}

variable "vnet_address_space" {
  description = "Plage CIDR du réseau virtuel principal."
  type        = list(string)
  default     = ["10.20.0.0/16"]
}

variable "app_subnet_prefix" {
  description = "Plage CIDR du sous-réseau applicatif (ex. Contoso IAM Portal)."
  type        = string
  default     = "10.20.1.0/24"
}

variable "private_endpoints_subnet_prefix" {
  description = "Plage CIDR du sous-réseau dédié aux Private Endpoints (Key Vault / Storage)."
  type        = string
  default     = "10.20.2.0/24"
}

variable "enable_azure_rbac_bindings" {
  description = "Lier les groupes Entra ID (02-terraform-entra-iac) aux rôles RBAC Azure."
  type        = bool
  default     = true
}

variable "enable_entra_diagnostic_settings" {
  description = "Envoyer les logs Microsoft Entra ID (Audit/Sign-in) vers Log Analytics (nécessite Entra ID P1/P2)."
  type        = bool
  default     = false
}

variable "log_retention_days" {
  description = "Durée de rétention des journaux dans Log Analytics (en jours)."
  type        = number
  default     = 30

  validation {
    condition     = var.log_retention_days >= 30 && var.log_retention_days <= 730
    error_message = "La rétention Log Analytics doit être comprise entre 30 et 730 jours."
  }
}

variable "tags" {
  description = "Tags de gouvernance appliqués à toutes les ressources."
  type        = map(string)
  default = {
    Project    = "Contoso-Maroc-IAM-Lab"
    ManagedBy  = "Terraform"
    DataClass  = "Lab-Synthetic"
    CostCenter = "IAM-Portfolio"
  }
}
