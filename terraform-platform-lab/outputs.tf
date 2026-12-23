output "project_name" {
  description = "Name of the platform project"
  value       = var.project_name
}

output "environment" {
  description = "Current environment"
  value       = var.environment
}

output "platform_file" {
  description = "Location of the generated platform file"
  value       = local_file.platform_info.filename
}
output "development_config" {
  description = "Development configuration file"
  value       = module.development.config_file
}

output "staging_config" {
  description = "Staging configuration file"
  value       = module.staging.config_file
}
