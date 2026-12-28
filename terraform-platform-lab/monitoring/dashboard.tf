resource "azurerm_portal_dashboard" "platform" {
  name                = "dash-platform-infrastructure-dev"
  resource_group_name = var.resource_group_name
  location            = var.location

  tags = {
    environment = "dev"
    managed_by  = "terraform"
    purpose     = "platform-monitoring"
  }

  dashboard_properties = file("${path.module}/dashboard-layout.json")
}
