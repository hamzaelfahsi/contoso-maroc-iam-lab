output "log_analytics_workspace_id" {
  value = azurerm_log_analytics_workspace.main.id
}

output "key_vault_id" {
  value = azurerm_key_vault.main.id
}

output "key_vault_uri" {
  value = azurerm_key_vault.main.vault_uri
}

output "workload_identity_client_id" {
  value = azurerm_user_assigned_identity.iam_workload.client_id
}

output "workload_identity_principal_id" {
  value = azurerm_user_assigned_identity.iam_workload.principal_id
}

output "storage_account_name" {
  value = azurerm_storage_account.audit_archive.name
}
