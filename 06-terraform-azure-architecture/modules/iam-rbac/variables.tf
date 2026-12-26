variable "enable_azure_rbac_bindings" {
  type = bool
}

variable "resource_group_id" {
  type = string
}

variable "log_analytics_workspace_id" {
  type = string
}

variable "key_vault_id" {
  type = string
}

variable "workload_identity_id" {
  type = string
}
