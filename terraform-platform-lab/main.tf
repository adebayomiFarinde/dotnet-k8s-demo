terraform {
  required_version = ">= 1.10.0, < 1.11.0"
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

resource "local_file" "platform_info" {
  filename = "${path.module}/platform.txt"

  content = <<EOT
Project: ${var.project_name}
Environment: ${var.environment}
Owner: ${var.owner}
EOT
}

module "development" {
  source = "./modules/platform-config"

  project_name     = var.project_name
  environment      = "dev"
  owner            = var.owner
  output_directory = path.module
}

module "staging" {
  source = "./modules/platform-config"

  project_name     = var.project_name
  environment      = "staging"
  owner            = var.owner
  output_directory = path.module
}
