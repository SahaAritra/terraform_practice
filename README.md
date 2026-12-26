# Azure Terraform Practice

This repository contains three independent Terraform configurations for Azure. Each directory has its own resources and Terraform state; apply and destroy them separately.

## Architecture

![Animated overall architecture for the independent VM, Blob Storage, and data source Terraform projects](./docs/overall-architecture.svg)

The projects do **not** currently connect the VM to Blob Storage. The Blob container is private (anonymous access is disabled), but the VM has no configured identity, storage permissions, or application code to read from or write to it. The `azure-data-source` project independently reads an existing resource group and creates a separate storage account; it does not configure a blob container or connect the account to the VM. The animated paths show Terraform provisioning and the Blob project's remote-state flow, not VM-to-Blob data traffic. Here, "private container" means anonymous blob access is disabled; it does not mean a private network endpoint is configured.

## Project directories

### `azure-data-source`

Looks up the existing `rg-data-source` resource group and reads its location. It creates a Standard LRS storage account named `tfstatestorage24042000` in that location; it does not create the resource group. Storage account names must be globally unique, so choose another name in `main.tf` if this one is unavailable. See [the data source project README](./azure-data-source/README.md) for prerequisites and deployment instructions.

### `azure-vnet-vm`

Creates a virtual network, subnet, static public IP, network security group, network interface, and Ubuntu 22.04 Linux virtual machine. The VM uses the `adminuser` account and the public key in `myapp_key.pub`. Its public IP is exposed through the `myapp_vm_pip` Terraform output.

The location and environment variables are declared in `variable.tf`; the environment variable is not currently used by the resources. See [the VM project README](./azure-vnet-vm/README.md) for setup and SSH instructions.

### `azure_blob_storage`

Declares two resource groups, a Standard LRS storage account, and a private blob container, all in East Asia. Terraform state is configured to use that container with the key `Aritra_Saha_data.txt`. The blob-upload resource is commented out, so the configuration does not currently upload an application data blob.

The backend's resource group, account, and container must exist before `terraform init`. Since this configuration also declares those resources, bootstrap them separately or follow an established state-migration workflow. See [the Blob Storage project README](./azure_blob_storage/README.md).

## Prerequisites

- Terraform
- Azure CLI
- An Azure subscription with permissions to create the configured resources

Authenticate before running Terraform:

```powershell
az login
az account show
```

Select a subscription if needed:

```powershell
az account set --subscription "<subscription-id>"
```

## Deploy

Run Terraform separately in each project directory. For example, to deploy the VM:

```powershell
Set-Location .\azure-vnet-vm
terraform init
terraform fmt -check
terraform validate
terraform plan
terraform apply
```

For Blob Storage, run the same Terraform workflow from `.\azure_blob_storage` after ensuring its remote backend already exists. Review each plan before applying.

For the data source and storage account, run the same workflow from `.\azure-data-source`. The `rg-data-source` resource group must already exist in the selected subscription.

Destroying resources is also a per-project operation. Review `terraform plan -destroy` before running `terraform destroy`; destroying the storage backend can make its state unavailable.

## Security notes

- The VM network security rule currently allows SSH (TCP port 22) from any source (`*`). Restrict this to a trusted IP address before using the VM.
- Keep the VM private key, Terraform state files, and any sensitive variable files out of version control. Never share private keys or state files.
- Terraform state may contain sensitive data. Protect the remote state storage account and container with appropriate Azure access controls.
- Pushing changes to Git does not deploy resources; Terraform commands make changes in Azure.
