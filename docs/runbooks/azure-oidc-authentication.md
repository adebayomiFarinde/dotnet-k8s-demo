# Azure OIDC Authentication Runbook

**Purpose:** Diagnose GitHub Actions authentication to Azure and Terraform AzureRM backend/provider.
**Applies to:** dev, staging, monitoring. **Owner:** Platform engineering.

## Symptoms
- `a Tenant ID must be configured when authenticating with OIDC`
- `a Client ID must be configured when authenticating with OIDC`
- Azure login or Terraform backend authorization fails.

## Why it matters
GitHub OIDC exchanges a short-lived workflow identity token for Azure access. The GitHub job, Entra federated credential, backend, and provider must agree on the identity and trust scope. Backend access to Blob state and provider access to Azure resources are distinct permissions.

## Investigation (read-only)
1. Identify the exact failing workflow, job, commit and step. Distinguish `terraform init` backend failures from `terraform plan` provider failures.
2. Confirm the job has `id-token: write`, uses the intended protected environment, and calls `azure/login@v2` before Terraform.
3. Check that `AZURE_CLIENT_ID`, `AZURE_TENANT_ID`, `AZURE_SUBSCRIPTION_ID` exist at the correct GitHub repository/environment scope. Do not print their values.
4. Check that Terraform receives `ARM_CLIENT_ID`, `ARM_TENANT_ID`, `ARM_SUBSCRIPTION_ID`, `ARM_USE_OIDC=true`, `ARM_USE_AZUREAD=true`. Verify the job's actual environment, not merely YAML in another job.
5. In Entra ID, verify federated credential issuer, audience, and subject match the GitHub repository, branch or environment trust policy.
6. Check Azure RBAC separately: state container Blob Data Contributor, and appropriate resource scopes for the operation.
7. For PR-only static checks, prefer `terraform init -backend=false -input=false` followed by `terraform validate`; avoid exposing Azure credentials to untrusted PRs.

## Safe recovery
- Correct the workflow variable mapping or federated trust only after review. Keep IDs in GitHub secrets/variables, not source files.
- Do not add `use_cli=true` to an AzureRM backend or switch to managed identity to silence errors.
- Rerun the exact failing workflow on an authorized branch. Never run Apply as a test of authentication.

## Recovery verification
- Azure login succeeds, backend init succeeds when required, and plan/validate proceeds without missing-identity errors.
- No credentials or tokens appear in logs.

## References
- https://docs.github.com/actions/how-tos/secure-your-work/security-harden-deployments/oidc-in-azure
- https://developer.hashicorp.com/terraform/language/backend/azurerm
## Incident record
Record incident time (UTC), environment, affected resources, GitHub run URL, symptoms, impact, investigator, decisions, and recovery evidence. Redact secrets, tokens, state contents and personal data.

## Escalation
If the issue affects production, data integrity, authorization, or persists after read-only checks, pause deployments and escalate to the platform owner or Azure administrator. Do not bypass approval gates.
