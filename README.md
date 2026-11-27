# Azure Infrastructure Fundamentals with Terraform

This project is a hands-on lab created to practice provisioning **Microsoft Azure infrastructure using Terraform**.

The environment covers fundamental Infrastructure as Code (IaC) concepts, including networking, virtual machines, security, storage, and Terraform outputs.

## Architecture

![Azure Architecture](/Pos-Funadamentos-Modulo-6.drawio.png)

## What This Lab Deploys

The Terraform configuration creates:

- 1 Resource Group
- 1 Virtual Network (`10.10.0.0/16`)
- 2 Subnets
  - `10.10.1.0/24` - Windows VM
  - `10.10.2.0/24` - Linux VM
- 1 Network Security Group
  - RDP (`TCP/3389`)
  - SSH (`TCP/22`)
- 1 Windows Server 2025 Virtual Machine
- 1 Ubuntu 24.04 LTS Virtual Machine
- 2 Public IP addresses
- 2 Network Interfaces
- 1 Azure Storage Account
- 1 Azure File Share

  ## Repository Structure

```text
├── main.tf
├── variables.tf
├── outputs.tf
├── terraform.tf
├── Pos-Funadamentos-Modulo-6.drawio.png
└── README.md
```

- `main.tf` - Azure infrastructure resources
- `variables.tf` - Input variables used by the configuration
- `outputs.tf` - VM information returned after deployment
- `terraform.tf` - Terraform and AzureRM provider configuration

## How to Reuse This Project

### 1. Prerequisites

Make sure you have:

- An Azure subscription
- Terraform installed
- Azure CLI installed
- Git installed
- An SSH key pair for the Linux VM

### 2. Clone the repository

```bash
git clone <repository-url>
cd azure-terraform-fundamentals
```

### 3. Authenticate to Azure

```bash
az login
```

Check the active subscription:

```bash
az account show
```

If necessary, select another subscription:

```bash
az account set --subscription "<subscription-id>"
```

### 4. Create your SSH key

The Linux VM uses SSH key authentication and expects the public key at:

```text
~/.ssh/id_ed25519.pub
```

If you don't have an SSH key, create one with:

```bash
ssh-keygen -t ed25519
```

### 5. Initialize Terraform

```bash
terraform init
```

### 6. Validate the configuration

```bash
terraform fmt
terraform validate
```

### 7. Review the deployment

```bash
terraform plan
```

Terraform will prompt for the Windows VM administrator password because `admin_password` is defined as a sensitive input variable.

### 8. Deploy the infrastructure

```bash
terraform apply
```

Enter the Windows administrator password when prompted and review the deployment before confirming.

### 9. Check the VM information

After deployment:

```bash
terraform output
```

Example:

```text
linux_vm = {
  "name"      = "vm-prd-eus-lnx02"
  "public_ip" = "<public-ip>"
  "username"  = "adminuser"
}

windows_vm = {
  "name"      = "vm-prd-eus-win01"
  "public_ip" = "<public-ip>"
  "username"  = "adminuser"
}
```

## Mounting the Azure File Share

Terraform creates the Azure Storage Account and the `fileshare01` Azure File Share. However, the file share still needs to be mounted manually inside the virtual machines after deployment.

The Azure Portal provides the connection commands for each operating system:

1. Open the **Storage Account** in the Azure Portal.
2. Go to **Data storage > File shares**.
3. Select `fileshare01`.
4. Select **Connect**.
5. Choose the appropriate operating system and follow the provided instructions.

### Windows

Choose a drive letter and copy the generated PowerShell command.

After running the command inside the Windows VM, the Azure File Share will be available as a mapped network drive.

### Linux

Copy and run the generated commands inside the Linux VM.

The commands will install the required CIFS utilities if necessary, create a mount point, and mount the Azure File Share.

### Validation

After mounting the share on both virtual machines, create a test file from one VM and verify that it is accessible from the other VM.

This confirms that both the Windows and Linux VMs can access the same Azure File Share.


## Destroying the Lab

When the environment is no longer needed:

```bash
terraform destroy
```

This removes the resources managed by Terraform and helps avoid unnecessary Azure costs.

## Security Note

This project was created for **learning purposes**.

The current Network Security Group allows SSH (`22`) and RDP (`3389`) from the Internet. For production environments, administrative access should be restricted to trusted networks or implemented through more secure solutions such as Azure Bastion or VPN connectivity.

## Author

**Ralph Hara**

Cloud Engineering | Microsoft Azure | Terraform | Infrastructure as Code
