# Lab 3 - Infrastructure Provisioning as Code

## Objective

Provision TaskFlow infrastructure declaratively using Terraform
and demonstrate infrastructure modification, state management,
idempotency and clean teardown.

## Tools Used

- Terraform v1.17.3
- Docker v29.9.3
- Docker Provider v3.9.0
- Random Provider v3.9.1
- Git Bash

## Configuration Files

- terraform/main.tf
- terraform/variables.tf
- terraform/outputs.tf
- terraform/.gitignore
- terraform/.terraform.lock.hcl

## Infrastructure Resources

- Four Docker containers: frontend, backend, PostgreSQL and Redis
- Four Docker image resources
- One dedicated Docker bridge network
- One persistent PostgreSQL volume
- Two randomly generated credentials

Total Terraform-managed resources: 12

## Provisioning Commands

terraform -chdir=./terraform init
terraform -chdir=./terraform fmt -recursive
terraform -chdir=./terraform validate
terraform -chdir=./terraform plan
terraform -chdir=./terraform apply

## Application Endpoints

Application: http://localhost:8091
Health: http://localhost:8091/health

Health response:

{"status":"ok","postgres":"ok","redis":"ok"}

## Infrastructure Modification

The frontend environment label was changed from development
to production.

Terraform replaced only the frontend container.

Apply result: 1 added, 0 changed, 1 destroyed.

Application health remained successful after replacement.

## State and Idempotency

Terraform state tracked 12 resources.

The following command returned exit code 0:

terraform -chdir=./terraform plan -detailed-exitcode

No changes. Your infrastructure matches the configuration.

## Security

- No hardcoded database password or JWT secret.
- Credentials generated using the Random provider.
- Terraform state and backup files excluded from Git.
- Provider plugins excluded from Git.
- Only frontend port published on localhost.

## Automated Verification

| Test | Score |
|------|-------|
| TC3.1 - HCL formatting | 2/2 |
| TC3.2 - Secrets and state security | 2/2 |
| TC3.3 - Initialization and validation | 3/3 |
| TC3.4 - Infrastructure coverage | 3/3 |
| TC3.5 - Idempotency | 3/3 |
| TC3.6 - State verification | 2/2 |

Total: 15/15 (100%)

Passed: 6
Failed: 0
Skipped: 0

## Written Questions

### 1. Explain declarative provisioning, providers and state.

Terraform uses declarative configuration to define the desired
infrastructure. It determines the operations required to achieve
that desired state.

Providers allow Terraform to communicate with infrastructure
platforms such as Docker and AWS.

The state file maps configuration resources to actual infrastructure
and helps Terraform detect changes and manage dependencies.

### 2. Explain the Terraform lifecycle.

- Init: Initializes the directory and downloads provider plugins.
- Plan: Calculates and displays proposed infrastructure changes.
- Apply: Executes approved changes and updates Terraform state.
- Destroy: Removes Terraform-managed infrastructure.

## Clean Infrastructure Teardown

The Terraform destroy plan identified 12 resources for removal.

Command:

terraform -chdir=./terraform destroy -no-color 2>&1 | tee ./terraform/destroy.log

Result:

Destroy complete! Resources: 12 destroyed.

## Post-Teardown Verification

- Terraform state list: Empty
- Terraform-managed containers: Removed
- Dedicated network: Removed
- Dedicated PostgreSQL volume: Removed
- Docker images configured with keep_locally = true
- Destroy evidence saved in terraform/destroy.log
- TF_EXPECT_DESTROYED=true configured in verify.env

Post-teardown verification result:

Passed: 5
Failed: 0
Skipped: 1
Score: 12/15

TC3.5 was intentionally skipped because the live infrastructure
had already been destroyed.

Live infrastructure verification score: 15/15 (100%).

All Lab 3 practical requirements completed successfully.
