resource "local_file" "platform_config" {
  filename = "${var.output_directory}/${var.project_name}-${var.environment}.txt"

  content = <<EOT
Project: ${var.project_name}
Environment: ${var.environment}
Owner: ${var.owner}
Managed By: Terraform
EOT
}
