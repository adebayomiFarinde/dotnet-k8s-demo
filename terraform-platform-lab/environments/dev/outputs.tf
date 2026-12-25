output "config_file" {
  value = module.platform.config_file
}

output "environment" {
  value = module.platform.environment
}

output "dev_vnet_id" {
  description = "Development virtual network ID"
  value       = module.azure_network.vnet_id
}

output "dev_app_subnet_id" {
  description = "Development application subnet ID"
  value       = module.azure_network.app_subnet_id
}

output "dev_aks_subnet_id" {
  description = "Development AKS subnet ID"
  value       = module.azure_network.aks_subnet_id
}

output "dev_app_nsg_id" {
  description = "Development application NSG ID"
  value       = module.azure_network.app_nsg_id
}
