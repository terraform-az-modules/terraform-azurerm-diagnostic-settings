##-----------------------------------------------------------------------------
## Outputs
##-----------------------------------------------------------------------------
output "diagnostic_setting_ids" {
  description = "Diagnostic setting IDs keyed by target."
  value       = module.diagnostic_settings.ids
}

output "log_analytics_workspace_id" {
  description = "Log Analytics Workspace ID."
  value       = module.log_analytics.workspace_id
}
