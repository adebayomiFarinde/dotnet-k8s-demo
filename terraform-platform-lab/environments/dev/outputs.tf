output "config_file" {
  value = module.platform.config_file
}

output "environment" {
  value = module.platform.environment
}
output "dev_vnet_id" {
  description = "Development virtual network ID"
  value       = azurerm_virtual_network.platform_dev.id
}

output "dev_app_subnet_id" {
  description = "Development application subnet ID"
  value       = azurerm_subnet.app_dev.id
}

output "dev_aks_subnet_id" {
  description = "Development AKS subnet ID"
  value       = azurerm_subnet.aks_dev.id
}

output "dev_app_nsg_id" {
  description = "Development application Network Security Group ID"
  value       = azurerm_network_security_group.app_dev.id
}
