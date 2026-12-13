# Azure Terraform Project

This project uses Terraform to create a basic Azure infrastructure environment with a Linux virtual machine.

![Azure Terraform architecture](docs/azure-terraform-architecture.svg)

## Resources Created

- Azure Resource Group
- Virtual Network and Subnet
- Public IP address
- Network Security Group with SSH access on port 22
- Network Interface
- Ubuntu 22.04 LTS Linux Virtual Machine

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/install)
- [Azure CLI](https://learn.microsoft.com/cli/azure/install-azure-cli)
- An active Azure subscription
- An SSH key pair

## Authentication

Sign in to Azure:

```powershell
az login
```

Verify the active subscription:

```powershell
az account show
```

Set a different subscription if necessary:

```powershell
az account set --subscription "<subscription-id>"
```

## SSH Key Setup

Generate an SSH key pair if you do not already have one:

```powershell
ssh-keygen -t rsa -b 4096 -f myapp_key
```

The Terraform configuration currently reads the public key from:

```text
D:/DevOps/AZURE-TF/myapp_key.pub
```

If you clone this project to another location, update that path in `main.tf`, or change it to a portable path such as:

```hcl
public_key = file("${path.module}/myapp_key.pub")
```

The private key and public key are excluded by `.gitignore` and should never be committed.

## Variables

Create a local `terraform.tfvars` file:

```hcl
location    = "East US"
environment = "dev"
```

The `environment` variable is currently declared but not used by the resources.

## Deployment

Initialize Terraform:

```powershell
terraform init
```

Review the execution plan:

```powershell
terraform plan
```

Create the Azure resources:

```powershell
terraform apply
```

When prompted, enter `yes` to confirm.

## Output

After deployment, Terraform outputs the VM's public IP address:

```powershell
terraform output myapp_vm_pip
```

Connect to the VM with the private key:

```powershell
ssh -i myapp_key adminuser@<public-ip-address>
```

## Destroy Resources

Remove all resources created by this project:

```powershell
terraform destroy
```

## Security Notes

- Never commit `myapp_key`, `terraform.tfstate`, `terraform.tfstate.backup`, or `terraform.tfvars`.
- The network security group currently allows SSH from any source (`*`). Restrict `source_address_prefix` to your public IP address for production use.
- Terraform state can contain sensitive values. For team or production use, store state in a secure remote backend.
