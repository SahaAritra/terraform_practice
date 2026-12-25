# Azure Terraform Practice

This repository contains two independent Terraform configurations for Azure. Each directory has its own resources and Terraform state; apply and destroy them separately.

## Architecture

```mermaid
flowchart TB
    subgraph VMProject["azure-vnet-vm"]
        VMTF["Terraform configuration"]
        VMGroup["Resource group: example-resources"]
        VNet["Virtual network: example-network<br/>10.0.0.0/16"]
        Subnet["Subnet: internal<br/>10.0.2.0/24"]
        NSG["Network security group<br/>Inbound TCP/22 from any source"]
        PublicIP["Static public IP: myapp-pip"]
        NIC["Network interface: example-nic"]
        VM["Ubuntu 22.04 VM: myapp-vm"]

        VMTF --> VMGroup
        VMGroup --> VNet --> Subnet --> NIC --> VM
        VMGroup --> NSG
        NSG -->|"Associated with"| NIC
        VMGroup --> PublicIP --> NIC
        Internet(("Internet")) -. "SSH TCP/22" .-> PublicIP
    end

    subgraph BlobProject["azure_blob_storage"]
        BlobTF["Terraform configuration"]
        BlobGroup["Resource group: rg-state"]
        ExtraGroup["Resource group: rg-state1"]
        Account["Storage account: tfstatestorage2404<br/>Standard / LRS"]
        Container["Private container: tfstatecontainer"]
        State["Terraform state key:<br/>Aritra_Saha_data.txt"]

        BlobTF --> BlobGroup
        BlobTF --> ExtraGroup
        BlobGroup --> Account --> Container --> State
        BlobTF -. "azurerm remote backend" .-> Container
    end
```

## Project directories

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

Destroying resources is also a per-project operation. Review `terraform plan -destroy` before running `terraform destroy`; destroying the storage backend can make its state unavailable.

## Security notes

- The VM network security rule currently allows SSH (TCP port 22) from any source (`*`). Restrict this to a trusted IP address before using the VM.
- Keep the VM private key, Terraform state files, and any sensitive variable files out of version control. Never share private keys or state files.
- Terraform state may contain sensitive data. Protect the remote state storage account and container with appropriate Azure access controls.
- Pushing changes to Git does not deploy resources; Terraform commands make changes in Azure.
