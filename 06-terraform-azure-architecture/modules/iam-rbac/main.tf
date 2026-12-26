# Récupération des groupes Entra ID déployés par 02-terraform-entra-iac
data "azuread_group" "gg_it_iam" {
  count        = var.enable_azure_rbac_bindings ? 1 : 0
  display_name = "GG-IT-IAM"
}

data "azuread_group" "gg_management" {
  count        = var.enable_azure_rbac_bindings ? 1 : 0
  display_name = "GG-Management"
}

# Direction IT : visibilité lecture seule sur tout le Resource Group
resource "azurerm_role_assignment" "management_reader" {
  count = var.enable_azure_rbac_bindings ? 1 : 0

  scope                = var.resource_group_id
  role_definition_name = "Reader"
  principal_id         = data.azuread_group.gg_management[0].object_id
}

# Équipe IAM : consultation des journaux de sécurité (Log Analytics)
resource "azurerm_role_assignment" "iam_monitoring_reader" {
  count = var.enable_azure_rbac_bindings ? 1 : 0

  scope                = var.log_analytics_workspace_id
  role_definition_name = "Monitoring Reader"
  principal_id         = data.azuread_group.gg_it_iam[0].object_id
}

# Identité non humaine (Managed Identity) : lecture seule des secrets Key Vault (sans client secret)
resource "azurerm_role_assignment" "workload_kv_secrets_user" {
  scope                = var.key_vault_id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = var.workload_identity_id
}
