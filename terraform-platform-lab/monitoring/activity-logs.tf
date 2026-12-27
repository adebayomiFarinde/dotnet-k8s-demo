data "azurerm_client_config" "current" {}

resource "azurerm_monitor_diagnostic_setting" "subscription_activity" {
  name = "diag-subscription-activity-platform"

  target_resource_id = "/subscriptions/${data.azurerm_client_config.current.subscription_id}"

  log_analytics_workspace_id = azurerm_log_analytics_workspace.platform.id

  enabled_log {
    category = "Administrative"
  }

  enabled_log {
    category = "Security"
  }

  enabled_log {
    category = "Policy"
  }
}
