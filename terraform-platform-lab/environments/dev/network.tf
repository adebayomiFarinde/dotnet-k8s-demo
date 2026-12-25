module "azure_network" {
  source = "../../modules/azure-network"

  environment         = "dev"
  resource_group_name = azurerm_resource_group.platform_dev.name
  location            = azurerm_resource_group.platform_dev.location

  vnet_address_space  = ["10.10.0.0/16"]
  app_subnet_prefixes = ["10.10.1.0/24"]
  aks_subnet_prefixes = ["10.10.2.0/24"]
}
