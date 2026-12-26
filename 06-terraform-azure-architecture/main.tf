resource "random_string" "suffix" {
  length  = 6
  upper   = false
  special = false
}

locals {
  name_prefix = "${var.project_prefix}-${var.environment}"
  tags        = merge(var.tags, { Environment = var.environment })
}

resource "azurerm_resource_group" "iam_platform" {
  name     = "rg-${local.name_prefix}-${var.location}"
  location = var.location
  tags     = local.tags
}

module "network" {
  source = "./modules/network"

  name_prefix                     = local.name_prefix
  location                        = azurerm_resource_group.iam_platform.location
  resource_group_name             = azurerm_resource_group.iam_platform.name
  vnet_address_space              = var.vnet_address_space
  app_subnet_prefix               = var.app_subnet_prefix
  private_endpoints_subnet_prefix = var.private_endpoints_subnet_prefix
  tags                            = local.tags
}

module "security_logging" {
  source = "./modules/security-logging"

  name_prefix                      = local.name_prefix
  unique_suffix                    = random_string.suffix.result
  location                         = azurerm_resource_group.iam_platform.location
  resource_group_name              = azurerm_resource_group.iam_platform.name
  tenant_id                        = data.azurerm_client_config.current.tenant_id
  log_retention_days               = var.log_retention_days
  enable_entra_diagnostic_settings = var.enable_entra_diagnostic_settings
  tags                             = local.tags
}

module "iam_rbac" {
  source = "./modules/iam-rbac"

  enable_azure_rbac_bindings = var.enable_azure_rbac_bindings
  resource_group_id          = azurerm_resource_group.iam_platform.id
  log_analytics_workspace_id = module.security_logging.log_analytics_workspace_id
  key_vault_id               = module.security_logging.key_vault_id
  workload_identity_id       = module.security_logging.workload_identity_principal_id
}
