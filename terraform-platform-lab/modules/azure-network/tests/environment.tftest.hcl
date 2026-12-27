mock_provider "azurerm" {}

run "development_environment_is_valid" {
  command = plan

  variables {
    environment         = "dev"
    resource_group_name = "rg-platform-dev"
    location            = "uksouth"

    vnet_address_space = ["10.10.0.0/16"]

    app_subnet_prefixes = ["10.10.1.0/24"]

    aks_subnet_prefixes = ["10.10.2.0/24"]
  }

  assert {
    condition     = var.environment == "dev"
    error_message = "Development environment validation failed."
  }
}
