terraform {
  required_version = ">= 1.10.0, < 1.11.0"
  backend "azurerm" {
    resource_group_name  = "rg-terraform-platform"
    storage_account_name = "tfstatebca719f7de62"
    container_name       = "tfstate"
    key                  = "staging.terraform.tfstate"

    use_azuread_auth = true
    use_cli          = true
  }
}
