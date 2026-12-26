# Centralisation des logs de sécurité (Audit Logs, Sign-in Logs, Key Vault)
resource "azurerm_log_analytics_workspace" "main" {
  name                = "law-${var.name_prefix}-${var.unique_suffix}"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "PerGB2018"
  retention_in_days   = var.log_retention_days
  tags                = var.tags
}

# Identité non humaine (Workload Identity) sans secret statique
resource "azurerm_user_assigned_identity" "iam_workload" {
  name                = "id-${var.name_prefix}-workload"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags
}

# Key Vault moderne sécurisé exclusivement par Azure RBAC (pas d'Access Policies legacy)
resource "azurerm_key_vault" "main" {
  name                       = "kv-${replace(var.name_prefix, "-", "")}-${var.unique_suffix}"
  location                   = var.location
  resource_group_name        = var.resource_group_name
  tenant_id                  = var.tenant_id
  sku_name                   = "standard"
  rbac_authorization_enabled = true
  soft_delete_retention_days = 7
  purge_protection_enabled   = false # Passer à true en production
  tags                       = var.tags
}

# Journalisation d'audit du Key Vault vers Log Analytics
resource "azurerm_monitor_diagnostic_setting" "key_vault" {
  name                       = "diag-kv-audit"
  target_resource_id         = azurerm_key_vault.main.id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.main.id

  enabled_log {
    category = "AuditEvent"
  }

  enabled_metric {
    category = "AllMetrics"
  }
}

# Stockage d'archivage / référence backend durci (TLS 1.2+, HTTPS uniquement, zéro accès public)
resource "azurerm_storage_account" "audit_archive" {
  name                            = substr("st${replace(var.name_prefix, "-", "")}${var.unique_suffix}", 0, 24)
  resource_group_name             = var.resource_group_name
  location                        = var.location
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  min_tls_version                 = "TLS1_2"
  https_traffic_only_enabled      = true
  allow_nested_items_to_be_public = false
  shared_access_key_enabled       = false # Authentification Entra ID uniquement (RBAC)
  tags                            = var.tags
}

# Flux Entra ID (Audit, Sign-in, Provisioning) -> Log Analytics (P1/P2 requis)
resource "azurerm_monitor_aad_diagnostic_setting" "entra_logs" {
  count = var.enable_entra_diagnostic_settings ? 1 : 0

  name                       = "diag-entra-to-law"
  log_analytics_workspace_id = azurerm_log_analytics_workspace.main.id

  enabled_log {
    category = "AuditLogs"
  }

  enabled_log {
    category = "SignInLogs"
  }

  enabled_log {
    category = "NonInteractiveUserSignInLogs"
  }

  enabled_log {
    category = "ProvisioningLogs"
  }
}
