variable "project_name" {
  description = "Name of the platform project"
  type        = string
}

variable "environment" {
  description = "Target environment"
  type        = string

  validation {
    condition     = contains(["dev", "staging"], var.environment)
    error_message = "Environment must be dev or staging."
  }
}

variable "owner" {
  description = "Platform owner"
  type        = string
}

variable "output_directory" {
  description = "Directory for generated configuration files"
  type        = string
}
