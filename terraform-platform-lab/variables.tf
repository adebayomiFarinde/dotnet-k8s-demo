variable "project_name" {
  description = "Name of the platform engineering project"
  type        = string
  default     = "dotnet-platform"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "dev"
}

variable "owner" {
  description = "Platform owner"
  type        = string
  default     = "Adebayomi"
}
