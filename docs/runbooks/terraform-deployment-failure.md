Terraform Deployment Failure Runbook

Purpose: Help engineers investigate failed Terraform deployments without risking infrastructure state.

Symptoms

1. GitHub Actions Terraform job fails.
2. Terraform initialization or planning fails.
3. Saved-plan verification fails.
4. Approved Apply fails.

Investigation

1. Identify the failed GitHub Actions job.
2. Read the exact Terraform error.
3. Determine whether the failure concerns authentication, backend, configuration, planning or Apply.
4. Review the proposed resource changes.
5. Check the Terraform state and backend configuration.
6. Verify the Git commit and saved-plan checksum.

Safe recovery

1. Correct the underlying configuration issue.
2. Commit the correction through a pull request.
3. Rerun Terraform validation and security scanning.
4. Generate a new Terraform plan.
5. Review the plan.
6. Apply only through the protected dev-apply environment.

Do not

1. Run an unreviewed Terraform Apply.
2. Delete Terraform state.
3. Force-unlock Terraform state without investigating the active lock.
4. Bypass GitHub approval requirements.

Recovery verification

1. Terraform workflow completes successfully.
2. Expected resources exist in Azure.
3. Terraform state matches the deployed infrastructure.
4. A fresh Terraform plan shows no unexpected changes.
