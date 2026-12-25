# Azure Blob Storage with Terraform

This project defines Azure infrastructure for a private Blob Storage container using Terraform.

## Resources

The configuration declares:

- Resource groups `rg-state` and `rg-state1` in `East Asia`
- A Standard, locally redundant storage account named `tfstatestorage2404`
- A private storage container named `tfstatecontainer`

The `azurerm_storage_blob` resource is currently commented out, so Terraform does not upload a blob.

## Architecture

```mermaid
flowchart TD
    TF["Terraform configuration"]

    subgraph Azure["Azure — East Asia"]
        RG["Resource group: rg-state"]
        RG1["Resource group: rg-state1"]
        SA["Storage account: tfstatestorage2404<br/>Standard / LRS"]
        Container["Private container: tfstatecontainer"]
        State["Terraform state<br/>Aritra_Saha_data.txt"]

        RG --> SA --> Container --> State
    end

    TF -->|"Provisions resources"| RG
    TF -->|"Provisions resource group"| RG1
    TF -.->|"azurerm backend"| Container
```

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/install)
- [Azure CLI](https://learn.microsoft.com/cli/azure/install-azure-cli)
- An active Azure subscription with permission to create these resources

Sign in and check the active subscription:

```powershell
az login
az account show
```

To select another subscription:

```powershell
az account set --subscription "<subscription-id>"
```

## Terraform State Backend

Terraform is configured to store state in the Azure Storage container `tfstatecontainer` using the key `Aritra_Saha_data.txt`. The resource group, storage account, and container used by this backend must exist before running `terraform init`.

These backend resources are also declared in `main.tf`. For a new deployment, bootstrap them separately before initializing this configuration, or configure and migrate state using your established Terraform backend workflow. Do not remove or rename the backend resources without first planning how to preserve the Terraform state.

## Deploy

Run these commands from this directory:

```powershell
terraform init
terraform fmt -check
terraform validate
terraform plan
terraform apply
```

Review the plan before applying and confirm when prompted. Pushing configuration to Git does not deploy or change Azure resources; Terraform commands do.

## Destroy

To remove resources managed by this configuration:

```powershell
terraform plan -destroy
terraform destroy
```

Destroying resources that contain Terraform state can make that state unavailable. Confirm the plan and backend implications before proceeding.
