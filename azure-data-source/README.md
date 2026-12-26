# Azure Data Source and Storage Account

This Terraform configuration looks up the existing Azure resource group
`rg-data-source` and creates a Standard, locally redundant (LRS) storage
account in that resource group's location. It does not create the resource
group.

The storage account name is currently `tfstatestorage24042000`. Azure storage
account names must be globally unique, 3–24 characters long, and contain only
lowercase letters and numbers. Change the `name` in `main.tf` if the name is
unavailable.

## Prerequisites

- Terraform
- Azure CLI
- An Azure subscription containing `rg-data-source`, with permission to read
  the resource group and create storage accounts

Sign in and verify the active subscription:

```powershell
az login
az account show
```

Select a different subscription if needed:

```powershell
az account set --subscription "<subscription-id>"
```

## Deploy

Run these commands from this folder:

```powershell
terraform init
terraform fmt -check
terraform validate
terraform plan
terraform apply
```

Review the plan before applying and enter `yes` at the confirmation prompt to
create the storage account. Running `terraform plan` alone does not change
Azure resources.

## Destroy

Review the proposed changes before destroying resources:

```powershell
terraform plan -destroy
terraform destroy
```

Destroying the storage account permanently deletes the account and its data.

## Security and local files

- The storage account currently has public network access enabled; this does
  not enable anonymous blob access. Configure networking and data-plane access
  separately if needed.
- Terraform state can contain sensitive values. The local state, backup,
  provider cache, and variable files are excluded by this folder's `.gitignore`.
- Keep `.terraform.lock.hcl` in version control to pin the selected provider
  version and checksums.
