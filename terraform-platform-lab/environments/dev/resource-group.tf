resource "azurerm_resource_group" "platform_dev" {
  name     = "rg-platform-dev"
  location = "uksouth"

  tags = {
    environment = "dev"
    project     = "dotnet-k8s-demo"
    managed_by  = "terraform"
  }
}
