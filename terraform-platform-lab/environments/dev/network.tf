resource "azurerm_virtual_network" "platform_dev" {
  name                = "vnet-platform-dev"
  location            = azurerm_resource_group.platform_dev.location
  resource_group_name = azurerm_resource_group.platform_dev.name

  address_space = ["10.10.0.0/16"]

  tags = {
    environment = "dev"
    project     = "dotnet-k8s-demo"
    managed_by  = "terraform"
  }
}

resource "azurerm_subnet" "app_dev" {
  name                 = "snet-app-dev"
  resource_group_name  = azurerm_resource_group.platform_dev.name
  virtual_network_name = azurerm_virtual_network.platform_dev.name

  address_prefixes = ["10.10.1.0/24"]
}

resource "azurerm_subnet" "aks_dev" {
  name                 = "snet-aks-dev"
  resource_group_name  = azurerm_resource_group.platform_dev.name
  virtual_network_name = azurerm_virtual_network.platform_dev.name

  address_prefixes = ["10.10.2.0/24"]
}
