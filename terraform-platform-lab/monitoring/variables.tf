variable "subscription_id" {
  description = "Azure subscription where monitoring will be deployed"
  type        = string
}

variable "resource_group_name" {
  description = "Existing Azure resource group for monitoring"
  type        = string
}

variable "location" {
  description = "Azure region for monitoring resources"
  type        = string
}

variable "workspace_name" {
  description = "Name of the Log Analytics workspace"
  type        = string
  default     = "law-platform-lab"
}

variable "retention_in_days" {
  description = "Number of days monitoring logs are retained"
  type        = number
  default     = 30

  validation {
    condition     = var.retention_in_days >= 30 && var.retention_in_days <= 730
    error_message = "Retention must be between 30 and 730 days."
  }
}

variable "tags" {
  description = "Tags applied to monitoring resources"
  type        = map(string)

  default = {
    project    = "dotnet-k8s-demo"
    managed_by = "terraform"
    purpose    = "monitoring"
  }
}
