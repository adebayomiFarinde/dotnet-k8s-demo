locals {
  tags = {
    environment = var.environment
    project     = "dotnet-k8s-demo"
    managed_by  = "terraform"
  }
}

resource "azurerm_virtual_network" "platform_dev" {
  name                = "vnet-platform-${var.environment}"
  location            = var.location
  resource_group_name = var.resource_group_name

  address_space = var.vnet_address_space

  tags = local.tags
}

resource "azurerm_subnet" "app_dev" {
  name                 = "snet-app-${var.environment}"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.platform_dev.name

  address_prefixes = var.app_subnet_prefixes
}

resource "azurerm_subnet" "aks_dev" {
  name                 = "snet-aks-${var.environment}"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.platform_dev.name

  address_prefixes = var.aks_subnet_prefixes
}

resource "azurerm_network_security_group" "app_dev" {
  name                = "nsg-platform-app-${var.environment}"
  location            = var.location
  resource_group_name = var.resource_group_name

  tags = local.tags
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

  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.app_dev.name
}

resource "azurerm_subnet_network_security_group_association" "app_dev" {
  subnet_id                 = azurerm_subnet.app_dev.id
  network_security_group_id = azurerm_network_security_group.app_dev.id
}

# Dedicated Network Security Group for the AKS subnet
resource "azurerm_network_security_group" "aks_dev" {
  name                = "nsg-aks-${var.environment}"
  location            = var.location
  resource_group_name = var.resource_group_name

  tags = local.tags
}

# Associate the AKS subnet with its dedicated NSG
resource "azurerm_subnet_network_security_group_association" "aks_dev" {
  subnet_id                 = azurerm_subnet.aks_dev.id
  network_security_group_id = azurerm_network_security_group.aks_dev.id
}
