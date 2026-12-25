moved {
  from = azurerm_virtual_network.platform_dev
  to   = module.azure_network.azurerm_virtual_network.platform_dev
}

moved {
  from = azurerm_subnet.app_dev
  to   = module.azure_network.azurerm_subnet.app_dev
}

moved {
  from = azurerm_subnet.aks_dev
  to   = module.azure_network.azurerm_subnet.aks_dev
}

moved {
  from = azurerm_network_security_group.app_dev
  to   = module.azure_network.azurerm_network_security_group.app_dev
}

moved {
  from = azurerm_network_security_rule.deny_internet_app
  to   = module.azure_network.azurerm_network_security_rule.deny_internet_app
}

moved {
  from = azurerm_subnet_network_security_group_association.app_dev
  to   = module.azure_network.azurerm_subnet_network_security_group_association.app_dev
}
