provider "azurerm" {
  features {}
}

data "azurerm_client_config" "current_client_config" {}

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

# ------------------------------------------------------------------------------
# Virtual Network
# ------------------------------------------------------------------------------
module "vnet" {
  source              = "terraform-az-modules/vnet/azurerm"
  version             = "1.0.4"
  name                = "app"
  environment         = "test"
  label_order         = ["name", "environment"]
  resource_group_name = module.resource_group.resource_group_name
  location            = module.resource_group.resource_group_location
  address_spaces      = ["10.0.0.0/16"]
}

# ------------------------------------------------------------------------------
# Subnet
# ------------------------------------------------------------------------------
module "subnet" {
  source               = "git::https://github.com/terraform-az-modules/terraform-azurerm-subnet.git?ref=feat/update-version"
  environment          = "test"
  label_order          = ["name", "environment", ]
  resource_group_name  = module.resource_group.resource_group_name
  location             = module.resource_group.resource_group_location
  virtual_network_name = module.vnet.vnet_name
  subnets = [
    {
      name            = "subnet1"
      subnet_prefixes = ["10.0.1.0/24"]
    }
  ]
}

# -----------------------------------------------------------------------------
# Log Analytics Workspace
# -----------------------------------------------------------------------------

module "log_analytics" {
  source = "git::https://github.com/terraform-az-modules/terraform-azurerm-log-analytics.git?ref=feat/update-version"
  # version = "2.0.0"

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
  # source  = "terraform-az-modules/storage/azurerm"
  # version = "3.2.0"
  source = "git::https://github.com/terraform-az-modules/terraform-azurerm-storage.git?ref=feat/version-update"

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

# ------------------------------------------------------------------------------
# Key Vault
# ------------------------------------------------------------------------------
module "vault" {
  source = "git::https://github.com/terraform-az-modules/terraform-azurerm-key-vault.git?ref=feat/update-version"

  name                = "core"
  environment         = "dev"
  label_order         = ["name", "environment", "location"]
  resource_group_name = module.resource_group.resource_group_name
  location            = module.resource_group.resource_group_location

  enable_access_policies        = true
  public_network_access_enabled = true

  admin_objects_ids = [
    data.azurerm_client_config.current_client_config.object_id
  ]

  reader_objects_ids = {
    "Key Vault Read User" = {
      role_definition_name = "Key Vault Reader"
      principal_id         = data.azurerm_client_config.current_client_config.object_id
    }

    "Key Vault Secret User" = {
      role_definition_name = "Key Vault Secrets User"
      principal_id         = data.azurerm_client_config.current_client_config.object_id
    }
  }

  diagnostic_setting_enable  = true
  log_analytics_workspace_id = module.log_analytics.workspace_id
  enable_private_endpoint    = false
}

# -----------------------------------------------------------------------------
# Diagnostic Settings
# -----------------------------------------------------------------------------

module "diagnostic_settings" {
  source = "../.."

  log_analytics_workspace_id     = module.log_analytics.workspace_id
  log_analytics_destination_type = "Dedicated"

  # Add every Azure resource that needs diagnostic settings as a separate entry
  # in this map. Set resource_id to the resource's Azure ID; for example, an AKS
  # entry can use resource_id = module.aks.cluster_id. The map key only needs to
  # be unique and stable. When category lists are omitted, the module discovers
  # and enables all log and metric categories supported by that resource.
  # Storage data-plane services require child IDs such as /blobServices/default.
  targets = {
    storage-account = {
      resource_id = module.storage_account.storage_account_id
      name        = "diag-storage-account"
    }
    blob-service = {
      resource_id = "${module.storage_account.storage_account_id}/blobServices/default"
      name        = "diag-storage-blob"
    }
  }

  timeouts = {
    create = "30m"
    read   = "5m"
    update = "30m"
    delete = "1h"
  }
}
