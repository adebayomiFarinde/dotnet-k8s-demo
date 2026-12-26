module "azure_network" {
  source = "../../modules/azure-network"

  environment         = "staging"
  resource_group_name = data.azurerm_resource_group.platform_staging.name
  location            = data.azurerm_resource_group.platform_staging.location

  vnet_address_space  = ["10.20.0.0/16"]
  app_subnet_prefixes = ["10.20.1.0/24"]
  aks_subnet_prefixes = ["10.20.2.0/24"]
}
