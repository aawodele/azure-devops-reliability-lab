# Azure DevOps Reliability Lab

Independent portfolio lab demonstrating repeatable cloud deployments and basic reliability controls. No employer infrastructure or credentials are included.

## Architecture

GitHub Actions -> tests / Terraform validation / container scan -> GHCR -> Azure Container Apps (manual Terraform deployment). Azure ingress routes HTTPS traffic to a non-root Python container; liveness and readiness probes check HTTP availability.

## Local verification

```sh
python -m unittest discover -s tests -v
docker build -t reliability-api .
docker run --rm -p 8080:8080 reliability-api
# In another terminal:
curl --fail http://localhost:8080/health
```

## Deploy

Push to main to publish a commit-tagged image after CI passes. Make the GHCR package public for this lab, or configure authenticated registry access separately. Install Azure CLI and Terraform, sign in with `az login`, select your subscription, and export ARM_SUBSCRIPTION_ID. Azure resources may incur charges.

```sh
cd terraform
terraform init
terraform validate
export TF_VAR_image=ghcr.io/aawodele/azure-devops-reliability-lab:YOUR_COMMIT_SHA
terraform plan -out=deploy.tfplan
terraform apply deploy.tfplan
curl --fail --retry 10 --retry-all-errors "$(terraform output -raw url)/health"
```

Replace YOUR_COMMIT_SHA with the published commit SHA. Prefer an image digest for immutable deployments. Keep local state private; use an access-controlled remote backend for team use.

## Runbook

If CI fails, inspect the failing test, validation or scan before publishing. If deployment fails, inspect Container Apps revision status and logs using Azure Portal. Verify image accessibility and probe paths. To roll back, set TF_VAR_image to the previous known-good image and review and apply a new Terraform plan. Verify /health and /ready afterward. These probes check process responsiveness, not external dependencies; this service has none.

## Cleanup

Run `terraform destroy` from terraform/ with the same subscription and image variable, review the plan and confirm. Remove unused GHCR images separately.

## Scope and limitations

This is a learning lab, not a production service. CI publishes images automatically; Azure deployment is manual. No cloud deployment, load testing or uptime claims are made. The Python service has no third-party dependencies. Container scanning covers packaged OS and runtime vulnerabilities. Production improvements include OIDC deployment, remote state, monitoring alerts, pinned action SHAs and authenticated registry access.