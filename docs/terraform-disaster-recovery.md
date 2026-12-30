# Terraform Disaster Recovery Runbook

**System:** Azure Platform Engineering Lab  
**Owner:** Platform engineering  
**Status:** Documented procedure; no restoration test has been confirmed.  
**Applies to:** Development, staging and monitoring Terraform roots.

## 1. Purpose and scope

Safely diagnose and recover from loss, corruption, accidental deletion, authentication failure or locking of Terraform remote state. The priority is to preserve existing Azure resources and prevent concurrent state writers.

## 2. State inventory

| Environment | Terraform root | Azure Blob state key |
| --- | --- | --- |
| Development | `terraform-platform-lab/environments/dev` | `dev.terraform.tfstate` |
| Staging | `terraform-platform-lab/environments/staging` | `staging.terraform.tfstate` |
| Monitoring | `terraform-platform-lab/monitoring` | `monitoring.terraform.tfstate` |

- Storage resource group: `rg-terraform-platform`
- Storage account: `tfstatebca719f7de62`
- State container: `tfstate`
- Separate saved-plan container: `terraform-plans`
- CI authentication: GitHub OIDC; Blob access is governed by Azure RBAC.

**Never assume the state key.** Confirm the current backend configuration before any recovery operation.

## 3. Detection and initial response

Typical symptoms:
- Terraform reports a state lock or lease conflict.
- Backend initialization fails or Azure Blob access is denied.
- A state blob is missing or unreadable.
- A plan proposes unexpected creation or destruction of existing resources.

Immediate actions:
1. Stop or pause the affected deployment workflow and notify the platform owner.
2. Identify the environment, repository commit, GitHub run and backend state key.
3. Check for concurrent plans, applies and manual Terraform operations.
4. Preserve error logs and incident timeline, excluding secrets and state contents.
5. **Do not Apply, force-unlock, delete blobs or push state during initial triage.**

## 4. Read-only diagnosis

1. Verify the Azure subscription, storage account, container and intended state key.
2. Inspect Azure Storage health, RBAC, OIDC variables and federated trust if access fails.
3. List state blobs with an authorized identity (names only):

```bash
az storage blob list \
  --account-name tfstatebca719f7de62 \
  --container-name tfstate \
  --auth-mode login \
  --query "[].name" --output table
```

4. In the appropriate initialized Terraform root, inspect addresses without exporting state:

```bash
terraform state list
```

5. Check whether blob versioning, blob soft delete and container soft delete were enabled **before** the incident; record retention periods and available recovery points.
6. Determine whether this is an authentication problem, active lock, deleted state, corrupt state or unexpected configuration change.

## 5. Decision guide

| Diagnosis | Safe next action |
| --- | --- |
| Missing OIDC identity values | Fix workflow variable scope and trust through review; do not embed credentials in code |
| Legitimate active state lock | Wait for the operation to finish |
| Stale lock after a terminated operation | Escalate and confirm no writer is active before considering an authorized force-unlock |
| Blob deleted or overwritten | Identify recoverable version or soft-deleted blob; verify exact key and recovery point |
| Corrupted state | Pause deployment, preserve evidence, compare verified backup metadata and obtain recovery approval |
| Unexpected plan changes | Investigate code, inputs, provider version and actual Azure resources before any Apply |

## 6. Controlled restoration procedure (approval required)

This section is a **decision checklist**, not permission to execute destructive state operations.

1. Obtain incident approval and establish a deployment freeze.
2. Verify that no plan or Apply process is writing to the affected state.
3. Confirm the exact state key, storage account and environment.
4. Identify a known-good Azure Blob version, soft-deleted object or protected backup and its timestamp.
5. Compare recovery point with known infrastructure changes; assess the risk of reverting newer state updates.
6. Have an authorized operator follow Microsoft's documented blob restoration method for the specific protection feature in use. Use a separate test copy where possible.
7. Reinitialize the correct Terraform root with the existing backend configuration and authorized OIDC credentials.
8. Run read-only state inspection and a **fresh plan**. Investigate every proposed destroy/recreate action.
9. Resume deployment only after independent review and explicit approval.

`terraform state push` can overwrite remote state and must not be a routine recovery step. HashiCorp documents it as an advanced disaster-recovery operation. `terraform force-unlock` must not be used while another writer might be active.

## 7. Recovery verification

- Correct state blob exists and is accessible with expected permissions.
- Terraform state lists the expected resource addresses.
- A fresh plan shows no unexpected changes.
- Existing Azure resources and monitoring remain available.
- GitHub approval, checksum and commit-verification controls remain in place.
- Incident record includes the root cause, recovery point, evidence and follow-up tasks.

## 8. Prevention and periodic review

- Review Blob versioning, blob soft delete and container soft delete availability and cost before enabling changes.
- Restrict Blob Data Contributor access to the required state containers.
- Maintain separate state keys for dev, staging and monitoring.
- Keep `.tfstate` and saved plan files out of Git.
- Monitor drift and ensure deployments use approved saved plans.
- Schedule a **non-destructive recovery tabletop exercise**; record whether a real restoration has been tested.

## 9. Escalation

Escalate immediately if state integrity is uncertain, the correct recovery point cannot be established, an active writer may exist, or the plan proposes destructive changes. Do not bypass GitHub protections to accelerate recovery.

## 10. Incident record template

- Incident ID:
- Detected at (UTC):
- Environment and state key:
- Symptoms and impact:
- Last known-good state / recovery point:
- Active Terraform runs checked:
- Approval and recovery decision:
- Verification result:
- Preventive actions:

## References

- https://developer.hashicorp.com/terraform/cli/state/recover
- https://developer.hashicorp.com/terraform/language/state/locking
- https://learn.microsoft.com/en-us/azure/storage/blobs/versioning-overview
- https://learn.microsoft.com/en-us/azure/storage/blobs/soft-delete-vs-versioning-options

