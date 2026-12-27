# Terraform State Recovery Runbook

**Project:** `dotnet-k8s-demo`  
**Scope:** Azure Terraform development and staging environments  
**Owner:** Platform engineering / authorized repository maintainers  
**Status:** Operational guide. Test recovery in an isolated environment before relying on it for production.

## 1. Purpose

Use this runbook when Terraform state is missing, corrupted, inaccessible, or inconsistent with deployed Azure resources. It prioritizes containment and investigation over immediate restoration. **Restoring state does not restore deleted Azure resources or application data.**

## 2. Environment inventory

| Environment | Terraform root | Expected backend container | Expected blob key | Deployment approval |
|---|---|---|---|---|
| Development | `terraform-platform-lab/environments/dev` | `tfstate` | `dev.terraform.tfstate` | `dev-apply` |
| Staging | `terraform-platform-lab/environments/staging` | `tfstate` | `staging.terraform.tfstate` | `staging-apply` |

The **storage account name, resource group, subscription, and tenant must be confirmed from the actual backend configuration and Azure Portal**. Do not assume `tfstate` is a storage account name: it is the container name in this project. Never use the `terraform-plans` container as the state backend.

## 3. Trigger conditions

- Terraform reports missing state, an unexpected empty state, or an inaccessible backend.
- State blob is deleted or overwritten.
- Terraform plan proposes recreating existing resources unexpectedly.
- A state lock appears stuck after a failed deployment.
- A deployment and Azure resource inventory disagree.

## 4. Immediate response: stop and preserve evidence

1. **Pause new Terraform Apply workflows** targeting the affected environment. Coordinate with anyone running Terraform locally; do not cancel an active operation without understanding its state.
2. Record the incident time, affected environment, Git commit, workflow run URL, last successful deployment, and incident owner.
3. Preserve relevant GitHub Actions logs and Azure Activity Log entries. Restrict access if they contain sensitive information.
4. **Do not** run `terraform apply`, `terraform destroy`, `terraform state push`, `terraform state rm`, `terraform init -migrate-state`, or `terraform force-unlock` as an initial troubleshooting action.
5. Do not upload state snapshots, access tokens, or raw plan files to issues, pull requests, or chat.

## 5. Read-only investigation

Run from the repository root, substituting the affected environment:

```bash
cd ~/projects/dotnet-k8s-demo
az account show --query '{subscription:name,id:id,tenantId:tenantId}' --output json
cd terraform-platform-lab/environments/dev  # use staging root for staging
terraform init -input=false
terraform state list
```

If `terraform init` fails, diagnose Azure authentication, backend account/container/key, networking, and blob data-plane RBAC before attempting recovery. Do not reconfigure the backend blindly.

Confirm the configured backend key and storage account in the environment's Terraform backend configuration. Compare the Azure Portal's current state blob, available versions, soft-deleted blobs, and deployment history. A successful `state list` only confirms what the selected backend currently records, not that it is correct.

### Capture a restricted diagnostic snapshot

Only if state is readable and the response team has approved handling sensitive state locally:

```bash
mkdir -p ~/terraform-state-backups
chmod 700 ~/terraform-state-backups
umask 077
terraform state pull > ~/terraform-state-backups/incident-state.json
python3 -m json.tool ~/terraform-state-backups/incident-state.json > /dev/null
sha256sum ~/terraform-state-backups/incident-state.json
```

The JSON check verifies syntax, **not** completeness or correctness. Keep backups out of Git and move them to approved encrypted storage with restricted access and retention controls. Do not share their raw contents.

## 6. Select the recovery path

| Situation | Preferred investigation / recovery path |
|---|---|
| Backend authentication or network error | Repair access first; do not replace state. |
| Blob accidentally deleted | Check Azure Blob soft delete, container soft delete, and backups. |
| Blob overwritten or corrupted | Inspect version history and validated backups; determine the last consistent state. |
| Azure resource exists but is missing from state | Assess controlled `terraform import` or `import` blocks, with review and approval. |
| Azure resource deleted but state still references it | Plan an approved infrastructure recovery; restoring state alone will not recreate data. |
| Lock remains after a failed run | Verify no Terraform operation is active; escalate before considering manual unlock. |

**Never restore a historical state merely because it is older.** Confirm its lineage, serial, environment, resource addresses, and consistency with actual Azure resources. Any state-changing recovery requires an approved change and an independent backup of the current state first.

## 7. Recovery authorization and execution

1. Incident owner documents the proposed action, evidence, risk, rollback options, and expected effect.
2. An authorized reviewer approves the specific environment and recovery procedure.
3. Pause all competing writers to the affected backend, including other workflows and local CLI sessions.
4. Take and securely retain a fresh backup of the current state when available.
5. Execute the chosen recovery procedure under a separate, reviewed incident plan. For Azure Blob undelete/version recovery, use the documented Azure Portal or CLI recovery method appropriate to the account's data-protection settings.
6. **Do not use `terraform state push` or `terraform force-unlock` without a separately approved, precisely scoped procedure.** Those commands can cause data loss or concurrent state writers.
7. Record who performed the recovery, when, which blob version or backup was used, and the outcome. Do not paste secret-bearing state into the incident record.

## 8. Post-recovery validation

From the correct Terraform root, after confirming credentials and backend:

```bash
terraform init -input=false
terraform state list
terraform plan -input=false -detailed-exitcode
```

Interpret `terraform plan -detailed-exitcode`:

- `0`: no proposed changes.
- `1`: error; investigate.
- `2`: proposed changes; **do not apply automatically**. Review the full plan and compare with Azure resources.

Also verify the Azure resources, their dependencies, expected network configuration, GitHub Actions deployment history, and application health where applicable. Resume deployments only after the incident owner approves closure.

## 9. Prevention and backup policy

- Use Microsoft Entra ID / OIDC authentication and narrowly scoped Blob data roles.
- Protect the state container separately from the temporary `terraform-plans` container.
- Review storage account encryption, networking, logging, soft delete, container soft delete, and blob versioning. These features must be enabled and tested before relying on them.
- Consider versioning and retention cost implications. Confirm account feature compatibility.
- Keep state locking enabled; coordinate GitHub workflow concurrency for all pipelines targeting the same state.
- Periodically verify encrypted backups and perform a **non-destructive isolated recovery rehearsal**.
- Record the backup owner, schedule, retention, storage location, and restoration test results in an access-restricted operational inventory.

## 10. Incident record template

| Field | Record |
|---|---|
| Incident ID / date | To be completed during incident |
| Environment | Dev or staging |
| Subscription / tenant | Verified identifiers |
| Backend account / container / key | Verified location |
| Last successful workflow / commit | Link and SHA |
| Symptoms and impact | Description |
| Current state lineage / serial | Record securely if appropriate |
| Candidate backup / blob version | Identifier and timestamp |
| Recovery decision and approval | Approver and reference |
| Validation results | State, plan, Azure and service checks |
| Follow-up actions | Owner and due date |

## 11. Official references

- [Terraform state and its purpose](https://developer.hashicorp.com/terraform/language/state)
- [AzureRM backend and locking](https://developer.hashicorp.com/terraform/language/backend/azurerm)
- [Terraform state pull](https://developer.hashicorp.com/terraform/cli/commands/state/pull)
- [Terraform remote state recovery cautions](https://developer.hashicorp.com/terraform/language/state/backends)
- [Azure Blob versioning](https://learn.microsoft.com/en-us/azure/storage/blobs/versioning-overview)
- [Azure Blob soft delete versus versioning](https://learn.microsoft.com/en-us/azure/storage/blobs/soft-delete-vs-versioning-options)

---

**Safety principle:** Investigate first, preserve evidence, require approval for state changes, and verify both Terraform state and real Azure infrastructure after recovery.
