output "config_file" {
  description = "Generated configuration file path"
  value       = local_file.platform_config.filename
}

output "environment" {
  description = "Environment configured by the module"
  value       = var.environment
}
