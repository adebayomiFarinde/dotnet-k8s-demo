# Azure Platform Engineering Lab | Terraform, GitHub Actions and Observability

**Author:** Adebayomi Farinde  
**Repository:** https://github.com/adebayomiFarinde/dotnet-k8s-demo  
**Status:** Learning and portfolio project; not represented as production-ready.

## Project overview

This project documents my transition from software engineering into platform engineering. I built and governed Azure infrastructure using Terraform, reusable modules, GitHub Actions, federated Azure authentication, remote state, monitoring, drift detection and security scanning.

**What it demonstrates:** Repeatable infrastructure delivery, separation of environments, controlled approvals, operational visibility and incident-response documentation.

## Architecture at a glance

1. A feature branch and pull request introduce Terraform changes.
2. Formatting, TFLint and Checkov check the proposed configuration.
3. GitHub Actions authenticates to Azure using OIDC for authorized infrastructure workflows.
4. Terraform reads remote state from Azure Blob Storage and generates a plan.
5. A protected approval process reviews the saved plan before Apply.
6. Azure Monitor and Log Analytics collect and query administrative activity.
7. A separate scheduled/manual workflow checks for Terraform drift without applying changes.

**Architecture diagram:** Add a sanitized diagram to `docs/architecture/` showing these relationships; do not include secrets or raw state.

## Repository map

| Location | Purpose |
| --- | --- |
| `terraform-platform-lab/environments/dev/` | Development Terraform root |
| `terraform-platform-lab/environments/staging/` | Staging Terraform root |
| `terraform-platform-lab/modules/azure-network/` | Reusable Azure networking module |
| `terraform-platform-lab/modules/platform-config/` | Reusable platform configuration module |
| `terraform-platform-lab/monitoring/` | Azure Monitor, Log Analytics, dashboard and alert configuration |
| `.github/workflows/` | CI, security, drift and approved deployment workflows |
| `docs/runbooks/` | Operational incident and recovery procedures |

## Key technical capabilities

### Infrastructure as Code
- Terraform-managed Azure resources across development, staging and monitoring configurations.
- Remote Azure Blob state with state locking.
- Version-controlled changes and reviewed deployment plans.

### Secure CI/CD
- GitHub Actions with Azure OIDC federation instead of long-lived deployment secrets.
- Saved-plan integrity checks, commit verification and protected `dev-apply` approval.
- Terraform version pinning and separate static security checks.

### Observability
- Log Analytics workspace `law-platform-lab` and subscription Activity Log export.
- Terraform-managed dashboard `dash-platform-infrastructure-dev` with four KQL tiles: activity over time, operations by status, recent administrative operations and Terraform identity activity.
- Terraform-managed alert rule and action group; **notification delivery has not been verified** because the lab subscription rejected the action-group test.

### Governance
- Manual drift plan and automated GitHub drift run both reported no changes at the time tested.
- TFLint and Checkov security scan passed; passing scans do not guarantee the absence of all vulnerabilities.
- Operational runbooks for deployment, OIDC, state locking, monitoring and drift.

## Evidence and validation

| Evidence | Result / qualification |
| --- | --- |
| Terraform monitoring drift check | Successful manual GitHub Actions run, no changes detected |
| Security scan | Reported successful; merged PR #42 |
| OIDC troubleshooting | Resolved in the project workflows |
| Monitoring dashboard | Four tiles reported present; data and alert delivery require separate validation |
| Operational runbooks | Reviewed and merged into `main` |
| Disaster recovery restoration test | Not yet performed |

Add sanitized links to successful workflow runs and screenshots here. Avoid publishing account IDs, personal email addresses, state snapshots or credentials.

## Operational safety

- Infrastructure Apply is performed through approved GitHub Actions, not ad hoc local Apply.
- Do not commit `.tfstate`, `.tfvars` with secrets, saved plans or credentials.
- Do not use `terraform state push`, force-unlock, or destructive recovery experiments without a reviewed incident procedure.

## Getting started for reviewers

1. Explore the Terraform roots and modules above.
2. Review `.github/workflows/terraform-security-scan.yaml` and `.github/workflows/terraform-monitoring-drift.yaml`.
3. Read the monitoring configuration and `docs/runbooks/`.
4. See the architecture and disaster recovery documents once published.

**Note:** Running the deployment workflows requires an appropriately configured Azure subscription, GitHub environments, OIDC trust and RBAC. Do not run Apply merely to review this repository.

## Lessons learned

- Backend authentication and provider authentication require careful configuration.
- `terraform init -backend=false` is useful for static validation but not a substitute for initializing remote state before a live plan.
- Terraform state, cloud infrastructure and dashboard rendering must each be validated separately.
- A safe deployment pipeline should reject unexpected resource actions and preserve approval boundaries.

## Current limitations and next improvements

- Verify Blob versioning, blob soft delete and container soft delete settings and their cost implications.
- Exercise state restoration only in an isolated test environment with approved procedures.
- Verify alert notification delivery on a supported subscription.
- Document recovery objectives, operational ownership and a complete architecture diagram.
- Review subscription-scoped Monitoring Contributor permission for least privilege.

## Documentation

- [Terraform disaster recovery runbook](docs/runbooks/terraform-disaster-recovery.md)
- [Operational runbooks](docs/runbooks/)
- [Architecture documentation](docs/architecture/)

## References

- https://developer.hashicorp.com/terraform/cli/state/recover
- https://learn.microsoft.com/en-us/azure/storage/blobs/soft-delete-vs-versioning-options
- https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/customizing-your-repository/about-readmes
