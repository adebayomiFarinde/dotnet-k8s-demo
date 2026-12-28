resource "azurerm_portal_dashboard" "platform" {
  name                = "dash-platform-infrastructure-dev"
  resource_group_name = var.resource_group_name
  location            = var.location

  tags = {
    environment = "dev"
    managed_by  = "terraform"
    purpose     = "platform-monitoring"
  }

  dashboard_properties = jsonencode({
    lenses = {
      "0" = {
        order = 0

        parts = {
          "0" = {
            position = {
              x       = 0
              y       = 0
              rowSpan = 2
              colSpan = 6
            }

            metadata = {
              inputs = []

              type = "Extension/HubsExtension/PartType/MarkdownPart"

              settings = {
                content = {
                  settings = {
                    title    = "Platform Infrastructure"
                    subtitle = "Development Environment"

                    content = <<-EOT
                      # Azure Platform Monitoring

                      **Environment:** Development

                      **Resource group:** rg-platform-dev

                      **Log Analytics:** law-platform-lab

                      **Managed by:** Terraform and GitHub Actions

                      ## Monitoring Objectives

                      - Track Azure infrastructure activity
                      - Investigate failed operations
                      - Monitor deployment identity activity
                      - Review infrastructure changes
                    EOT
                  }
                }
              }
            }
          }

          "1" = {
            position = {
              x       = 6
              y       = 0
              rowSpan = 2
              colSpan = 6
            }

            metadata = {
              inputs = []

              type = "Extension/HubsExtension/PartType/MarkdownPart"

              settings = {
                content = {
                  settings = {
                    title    = "Monitoring Resources"
                    subtitle = "Azure Observability"

                    content = <<-EOT
                      # Monitoring Components

                      **Workspace:** law-platform-lab

                      **Activity Logs:** Subscription diagnostic setting

                      **Alert:** Failed administrative operations

                      **Action Group:** ag-platform-infrastructure-alerts

                      **Notification test:** Not verified
                    EOT
                  }
                }
              }
            }
          }
        }
      }
    }

    metadata = {
      model = {}
    }
  })
}
