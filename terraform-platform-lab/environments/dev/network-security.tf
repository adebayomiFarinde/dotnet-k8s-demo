resource "azurerm_network_security_group" "app_dev" {
  name                = "nsg-platform-app-dev"
  location            = azurerm_resource_group.platform_dev.location
  resource_group_name = azurerm_resource_group.platform_dev.name

  tags = {
    environment = "dev"
    project     = "dotnet-k8s-demo"
    managed_by  = "terraform"
  }
}

resource "azurerm_network_security_rule" "deny_internet_app" {
  name      = "Deny-Internet-Inbound"
  priority  = 200
  direction = "Inbound"
  access    = "Deny"
  protocol  = "*"

  source_port_range      = "*"
  destination_port_range = "*"

  source_address_prefix      = "Internet"
  destination_address_prefix = "*"

  resource_group_name         = azurerm_resource_group.platform_dev.name
  network_security_group_name = azurerm_network_security_group.app_dev.name
}

resource "azurerm_subnet_network_security_group_association" "app_dev" {
  subnet_id                 = azurerm_subnet.app_dev.id
  network_security_group_id = azurerm_network_security_group.app_dev.id
}
