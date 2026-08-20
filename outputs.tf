##-----------------------------------------------------------------------------
## Outputs
##-----------------------------------------------------------------------------
output "id" {
  description = "ID of the Azure Monitor Diagnostic Setting."
  value       = azurerm_monitor_diagnostic_setting.main.id
}

output "name" {
  description = "Name of the Azure Monitor Diagnostic Setting."
  value       = azurerm_monitor_diagnostic_setting.main.name
}

output "resource" {
  description = "Full Azure Monitor Diagnostic Setting resource object."
  value       = azurerm_monitor_diagnostic_setting.main.id
}

output "target_resource_id" {
  description = "ID of the resource monitored by this diagnostic setting."
  value       = azurerm_monitor_diagnostic_setting.main.target_resource_id
}
