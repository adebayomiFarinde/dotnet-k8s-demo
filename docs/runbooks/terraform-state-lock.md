# Terraform State Lock Runbook

**Purpose:** Investigate Azure Blob remote-state locking without corrupting shared Terraform state.
**Applies to:** dev, staging, monitoring. **Owner:** Platform engineering.

## Symptoms
- `Acquiring state lock` takes unexpectedly long.
- `Error acquiring the state lock` or a lease/lock conflict.

## Why it matters
State locking prevents concurrent operations from writing inconsistent Terraform state. A lock may be held by a valid active plan or Apply, not necessarily stuck.

## Investigation (read-only)
1. Identify Terraform root and backend state key; never confuse dev, staging and monitoring state.
2. Inspect GitHub Actions runs, concurrency groups and recent manual Terraform commands for active operations.
3. Capture the lock error's ID, owner and timestamp privately; do not publish state or credentials.
4. Confirm the remote Blob container and account are accessible and the state object is intact.
5. Wait for an active legitimate operation to finish; rerun the plan only after the lock releases.

## Safe recovery
- Do not use `-lock=false` to bypass a conflict.
- Do not delete state, delete a Blob lease, or force-unlock while another writer may be active.
- Only if your own operation terminated and automatic unlocking failed, follow a documented, authorized `terraform force-unlock LOCK_ID` procedure after verifying no active writers. Record approval and evidence.
- Never use `terraform state push` as a routine lock fix.

## Recovery verification
- A normal plan acquires and releases the lock.
- State is accessible and a fresh plan shows only expected changes.
- GitHub concurrency and approval protection remain intact.

## References
- https://developer.hashicorp.com/terraform/language/state/locking
- https://developer.hashicorp.com/terraform/cli/commands/force-unlock
## Incident record
Record incident time (UTC), environment, affected resources, GitHub run URL, symptoms, impact, investigator, decisions, and recovery evidence. Redact secrets, tokens, state contents and personal data.

## Escalation
If the issue affects production, data integrity, authorization, or persists after read-only checks, pause deployments and escalate to the platform owner or Azure administrator. Do not bypass approval gates.
