##-----------------------------------------------------------------------------
## Locals
##-----------------------------------------------------------------------------
locals {
  diagnostic_destination_count = length(compact([
    for destination in [
      var.log_analytics_workspace_id,
      var.storage_account_id,
      var.eventhub_authorization_rule_id,
      var.partner_solution_id,
    ] : destination == null ? null : trimspace(destination)
  ]))

  has_logs    = length(var.logs) > 0
  has_metrics = length(var.metrics) > 0

  has_diagnostic_data = local.has_logs || local.has_metrics
}