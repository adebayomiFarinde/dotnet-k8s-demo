# Terraform Infrastructure Drift Runbook

**Purpose:** Investigate proposed changes detected by the automated monitoring drift workflow.
**Workflow:** `.github/workflows/terraform-monitoring-drift.yaml`.

## Symptoms
- Scheduled/manual drift job fails with exit code 2.
- Terraform plan proposes update, create, delete or replace.
- A resource was changed in Azure Portal outside the Terraform process.

## Why it matters
A proposed plan difference can be genuine manual drift, intentional code changes, provider behavior, or changed inputs. Treat it as an investigation signal, not automatic permission to Apply.

## Investigation (read-only)
1. Open the drift job summary and capture the commit, root, resource address and action.
2. Interpret `terraform plan -detailed-exitcode`: 0 no changes; 1 error; 2 proposed changes.
3. Compare the plan against reviewed Terraform commits and approved change requests.
4. Check Azure Activity Logs for who changed the resource and when, if available.
5. Verify input variables, provider version, backend state key and workspace match the intended environment.
6. Classify the difference: authorized configuration change, unauthorized drift, external deletion, or false/benign difference.
7. Escalate destructive or identity/security-related changes before remediation.

## Safe recovery
- Never auto-apply drift. Decide whether to restore the declared Terraform configuration or intentionally update it to reflect an approved change.
- Make code changes in a feature branch, pass TFLint/Checkov and review a new sanitized plan.
- Use protected `dev-apply` approval and a fresh verified saved plan for any Apply.
- Never hand-edit or overwrite Terraform state as a routine drift fix.

## Recovery verification
- A new drift run reports no unexpected changes.
- The intended resource settings are verified in Azure.
- Record root cause and prevention actions.

## References
- https://developer.hashicorp.com/terraform/cli/commands/plan
- https://developer.hashicorp.com/terraform/language/state/backends
## Incident record
Record incident time (UTC), environment, affected resources, GitHub run URL, symptoms, impact, investigator, decisions, and recovery evidence. Redact secrets, tokens, state contents and personal data.

## Escalation
If the issue affects production, data integrity, authorization, or persists after read-only checks, pause deployments and escalate to the platform owner or Azure administrator. Do not bypass approval gates.
