output "log_analytics_workspace_id" {
  description = "Azure resource ID of the Log Analytics workspace"

  value = azurerm_log_analytics_workspace.platform.id
}

output "log_analytics_workspace_guid" {
  description = "Workspace GUID used for log queries"

  value = azurerm_log_analytics_workspace.platform.workspace_id
}

output "log_analytics_workspace_name" {
  description = "Name of the Log Analytics workspace"

  value = azurerm_log_analytics_workspace.platform.name
}
