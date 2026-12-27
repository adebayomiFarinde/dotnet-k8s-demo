variable "environment" {
  description = "Deployment environment"
  type        = string

  validation {
    condition     = contains(["dev", "staging"], var.environment)
    error_message = "Environment must be dev or staging."
  }
}

variable "resource_group_name" {
  description = "Existing Azure resource group"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "vnet_address_space" {
  description = "VNet address space"
  type        = list(string)
}

variable "app_subnet_prefixes" {
  description = "Application subnet address prefixes"
  type        = list(string)
}

variable "aks_subnet_prefixes" {
  description = "AKS subnet address prefixes"
  type        = list(string)
}
