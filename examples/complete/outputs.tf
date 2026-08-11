##-----------------------------------------------------------------------------
## Outputs
##-----------------------------------------------------------------------------
output "diagnostic_setting_id" {
  description = "Diagnostic Setting resource ID."
  value       = module.diagnostic_settings.id
}

output "diagnostic_setting_name" {
  description = "Diagnostic Setting name."
  value       = module.diagnostic_settings.name
}

output "target_resource_id" {
  description = "Target resource ID."
  value       = module.diagnostic_settings.target_resource_id
}

output "log_analytics_workspace_id" {
  description = "Log Analytics Workspace ID."
  value       = module.log_analytics.workspace_id
}
