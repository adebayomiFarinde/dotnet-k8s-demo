variable "alert_email" {
  description = "Email address for Azure infrastructure alerts"
  type        = string
  sensitive   = true
}

resource "azurerm_monitor_action_group" "platform_alerts" {
  name                = "ag-platform-infrastructure-alerts"
  resource_group_name = var.resource_group_name
  short_name          = "platform"

  email_receiver {
    name                    = "platform-owner"
    email_address           = var.alert_email
    use_common_alert_schema = true
  }
}

resource "azurerm_monitor_scheduled_query_rules_alert_v2" "failed_operations" {
  name                = "alert-platform-failed-operations"
  resource_group_name = var.resource_group_name
  location            = var.location

  evaluation_frequency = "PT5M"
  window_duration      = "PT15M"

  scopes = [
    azurerm_log_analytics_workspace.platform.id
  ]

  severity                = 2
  enabled                 = true
  auto_mitigation_enabled = true

  criteria {
    query = <<-KQL
      AzureActivity
      | where TimeGenerated > ago(15m)
      | where ActivityStatusValue =~ "Failed"
      | where CategoryValue =~ "Administrative"
    KQL

    time_aggregation_method = "Count"
    operator                = "GreaterThan"
    threshold               = 0
  }

  action {
    action_groups = [
      azurerm_monitor_action_group.platform_alerts.id
    ]
  }

  description = "Detects failed Azure administrative operations."
}
