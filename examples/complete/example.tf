provider "azurerm" {
  features {}
}

data "azurerm_monitor_diagnostic_categories" "storage" {
  resource_id = "${module.storage_account.storage_account_id}/blobServices/default"
}

# -----------------------------------------------------------------------------
# Resource Group
# -----------------------------------------------------------------------------

module "resource_group" {
  source  = "terraform-az-modules/resource-group/azurerm"
  version = "1.0.4"

  name        = "diagnostic-settings-test"
  location    = var.location
  environment = var.environment

  extra_tags = var.extra_tags
}

# -----------------------------------------------------------------------------
# Log Analytics Workspace
# -----------------------------------------------------------------------------

module "log_analytics" {
  source  = "terraform-az-modules/log-analytics/azurerm"
  version = "2.0.0"

  name                = "law-diagnostic-settings-test"
  location            = var.location
  resource_group_name = module.resource_group.resource_group_name
  environment         = var.environment
  extra_tags          = var.extra_tags
}

# -----------------------------------------------------------------------------
# Storage Account
# -----------------------------------------------------------------------------

module "storage_account" {
  source  = "terraform-az-modules/storage/azurerm"
  version = "3.2.0"

  storage_account_name = "diagsettingstest01"

  location            = var.location
  resource_group_name = module.resource_group.resource_group_name

  account_tier             = "Standard"
  account_replication_type = "LRS"

  public_network_access_enabled = true
  shared_access_key_enabled     = true
  local_user_enabled            = true

  environment = var.environment
  extra_tags  = var.extra_tags
}

# -----------------------------------------------------------------------------
# Diagnostic Settings
# -----------------------------------------------------------------------------

module "diagnostic_settings" {
  source = "../.."

  name               = "diag-storage"
  target_resource_id = "${module.storage_account.storage_account_id}/blobServices/default"

  log_analytics_workspace_id = module.log_analytics.workspace_id

  log_analytics_destination_type = "Dedicated"

  logs = [
    {
      category = "StorageRead"
    },
    {
      category = "StorageWrite"
    },
    {
      category = "StorageDelete"
    }
  ]

  metrics = [
    {
      category = "Transaction"
    }
  ]

  timeouts = {
    create = "30m"
    read   = "5m"
    update = "30m"
    delete = "1h"
  }
}
