variable "project_name" {
  description = "Name of the platform engineering project"
  type        = string
  default     = "dotnet-platform"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging"], var.environment)
    error_message = "Environment must be dev or staging."
  }
}

variable "owner" {
  description = "Platform owner"
  type        = string
  default     = "Adebayomi"
}
