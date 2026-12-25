output "vnet_id" {
  description = "Virtual network ID"
  value       = azurerm_virtual_network.platform_dev.id
}

output "app_subnet_id" {
  description = "Application subnet ID"
  value       = azurerm_subnet.app_dev.id
}

output "aks_subnet_id" {
  description = "AKS subnet ID"
  value       = azurerm_subnet.aks_dev.id
}

output "app_nsg_id" {
  description = "Application Network Security Group ID"
  value       = azurerm_network_security_group.app_dev.id
}
