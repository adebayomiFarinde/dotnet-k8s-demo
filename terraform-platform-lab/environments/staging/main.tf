terraform {
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }

    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

module "platform" {
  source = "../../modules/platform-config"

  project_name     = "dotnet-k8s-demo"
  environment      = "staging"
  owner            = "Adebayomi"
  output_directory = path.module
}
