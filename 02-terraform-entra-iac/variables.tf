variable "tenant_id" {
  description = "ID du locataire Microsoft Entra ID (passé via terraform.tfvars, jamais commité)."
  type        = string
}

variable "tenant_domain" {
  description = "Domaine principal du locataire Entra ID (ex. contosolab.onmicrosoft.com)."
  type        = string
}

variable "enable_conditional_access" {
  description = "Activer le déploiement des politiques Conditional Access (nécessite Entra ID P1/P2)."
  type        = bool
  default     = false
}

variable "breakglass_user_principal_names" {
  description = "UPN des comptes Break-Glass à exclure systématiquement des politiques Conditional Access."
  type        = list(string)
  default     = []

  validation {
    condition     = !var.enable_conditional_access || length(var.breakglass_user_principal_names) >= 1
    error_message = "Au moins un compte Break-Glass doit être fourni lorsque enable_conditional_access = true afin d'éviter tout verrouillage du tenant."
  }
}

variable "conditional_access_state" {
  description = "État des politiques Conditional Access. Déployer toujours en Report-only en premier."
  type        = string
  default     = "enabledForReportingButNotEnforced"

  validation {
    condition     = contains(["enabledForReportingButNotEnforced", "disabled", "enabled"], var.conditional_access_state)
    error_message = "Valeurs autorisées : enabledForReportingButNotEnforced, disabled, enabled."
  }
}

variable "manage_directory_roles" {
  description = "Attribuer les rôles d'annuaire RBAC via Terraform (mettre à false si les rôles sont déjà gérés en éligibles PIM)."
  type        = bool
  default     = true
}

variable "portal_redirect_uris" {
  description = "Redirect URIs exactes pour la plateforme SPA de Contoso IAM Portal (HTTPS obligatoire hors localhost)."
  type        = list(string)
  default     = ["http://localhost:3000/callback"]
}
