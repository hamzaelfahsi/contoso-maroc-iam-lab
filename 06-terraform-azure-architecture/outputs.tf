output "resource_group_name" {
  description = "Nom du Resource Group hébergeant la plateforme IAM Azure."
  value       = azurerm_resource_group.iam_platform.name
}

output "vnet_id" {
  description = "ID du réseau virtuel segmenté."
  value       = module.network.vnet_id
}

output "key_vault_uri" {
  description = "URI du Key Vault sécurisé en mode Azure RBAC."
  value       = module.security_logging.key_vault_uri
}

output "log_analytics_workspace_id" {
  description = "ID du Log Analytics Workspace centralisé."
  value       = module.security_logging.log_analytics_workspace_id
}

output "workload_identity_client_id" {
  description = "Client ID de la Managed Identity (identité non humaine sans secret)."
  value       = module.security_logging.workload_identity_client_id
}

output "audit_storage_account_name" {
  description = "Nom du Storage Account privé d'archivage."
  value       = module.security_logging.storage_account_name
}
