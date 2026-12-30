# Azure Monitoring Dashboard Runbook

**Purpose:** Troubleshoot `dash-platform-infrastructure-dev` and its Log Analytics tiles.
**Workspace:** `law-platform-lab` | **Resource group:** `rg-platform-dev`.

## Symptoms
- Dashboard resource exists but a tile is blank or errors.
- KQL query returns no records.
- Alert is deployed but notifications are unverified.

## Why it matters
Dashboard resource provisioning, query execution, log ingestion, RBAC access, and alert notification are separate layers. A successful Terraform Apply does not prove each layer is healthy.

## Investigation (read-only)
1. Confirm dashboard exists and the four expected tiles are present: activity over time, operations by status, recent administrative operations, and Terraform identity activity.
2. Check tile error messages and selected time range; the KQL queries in this lab use `ago(7d)`.
3. Run the tile's KQL directly in `law-platform-lab` Logs. Example:

```kusto
AzureActivity
| where TimeGenerated > ago(7d)
| summarize Events=count() by bin(TimeGenerated, 1h)
| order by TimeGenerated asc
```

4. If empty, confirm subscription diagnostic setting `diag-subscription-activity-platform` still targets the correct workspace and that Activity Logs are being exported.
5. Check workspace query permissions and data ingestion/retention; distinguish no matching activity from failed collection.
6. Check alert rule `alert-platform-failed-operations` and action group `ag-platform-infrastructure-alerts` independently. The free-subscription test limitation does **not** establish that alert evaluation is disabled; notification delivery remains unverified.
7. Review Terraform-managed dashboard JSON for resource IDs, query strings, tile layout and drift before any change.

## Safe recovery
- Fix query/time-range/RBAC or ingestion configuration through reviewed Terraform changes where managed.
- Export and review dashboard JSON before changing Terraform-managed tiles; manual pinning may be overwritten by the next Apply.
- Deploy only through the protected approved-plan workflow, never as a troubleshooting shortcut.

## Recovery verification
- Four tiles render; queries return expected results when matching data exists.
- Diagnostic export and workspace access are verified.
- Alert delivery is marked verified only after a real supported notification test.

## References
- https://learn.microsoft.com/en-us/troubleshoot/azure/azure-monitor/activity-logs/config-export/troubleshoot-activity-logs-forward
- https://learn.microsoft.com/en-us/azure/azure-monitor/logs/data-collection-troubleshoot
## Incident record
Record incident time (UTC), environment, affected resources, GitHub run URL, symptoms, impact, investigator, decisions, and recovery evidence. Redact secrets, tokens, state contents and personal data.

## Escalation
If the issue affects production, data integrity, authorization, or persists after read-only checks, pause deployments and escalate to the platform owner or Azure administrator. Do not bypass approval gates.
