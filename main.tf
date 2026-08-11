##-----------------------------------------------------------------------------
## Resources
##-----------------------------------------------------------------------------
resource "azurerm_monitor_diagnostic_setting" "main" {
  name               = var.name
  target_resource_id = var.target_resource_id

  eventhub_authorization_rule_id = var.eventhub_authorization_rule_id
  eventhub_name                  = var.eventhub_name
  log_analytics_destination_type = var.log_analytics_destination_type
  log_analytics_workspace_id     = var.log_analytics_workspace_id
  partner_solution_id            = var.partner_solution_id
  storage_account_id             = var.storage_account_id

  dynamic "enabled_log" {
    for_each = var.logs

    content {
      category       = try(enabled_log.value.category, null)
      category_group = try(enabled_log.value.category_group, null)
    }
  }

  dynamic "enabled_metric" {
    for_each = var.metrics

    content {
      category = enabled_metric.value.category
    }
  }

  lifecycle {
    precondition {
      condition = local.diagnostic_destination_count > 0

      error_message = "At least one diagnostic destination must be configured."
    }

    precondition {
      condition = local.has_diagnostic_data

      error_message = "At least one diagnostic log or metric must be configured."
    }

    precondition {
      condition = (
        var.eventhub_name == null ||
        var.eventhub_authorization_rule_id != null
      )

      error_message = "eventhub_name can only be used when eventhub_authorization_rule_id is also configured."
    }
  }

  timeouts {
    create = var.timeouts.create
    read   = var.timeouts.read
    update = var.timeouts.update
    delete = var.timeouts.delete
  }
}