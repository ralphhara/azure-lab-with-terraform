# ============================================================
# RESOURCE GROUP
# ============================================================
resource "azurerm_resource_group" "rg-pos" {
  name     = "rg-pos-fundamentals"
  location = "East US"
  tags = {
    environment = "pos"
    module      = "fundamentals"
    owner       = "ralph.hara"
  }
}

# ============================================================
# VIRTUAL NETWORK
# ============================================================
resource "azurerm_virtual_network" "vnet" {
  name                = "vnet-prd-eus-01"
  address_space       = ["10.10.0.0/16"]
  location            = azurerm_resource_group.rg-pos.location
  resource_group_name = azurerm_resource_group.rg-pos.name

  tags = {
    environment = "pos"
    module      = "fundamentals"
    owner       = "ralph.hara"
  }
}

# ============================================================
# SUBNET 01
# ============================================================
resource "azurerm_subnet" "subnet01" {
  name                 = "snet-prd-eus-01"
  resource_group_name  = azurerm_resource_group.rg-pos.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = ["10.10.1.0/24"]
}

# ============================================================
# SUBNET 02
# ============================================================
resource "azurerm_subnet" "subnet02" {
  name                 = "snet-prd-eus-02"
  resource_group_name  = azurerm_resource_group.rg-pos.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = ["10.10.2.0/24"]
}

# ============================================================
# NETWORK SECURITY GROUP
# ============================================================
resource "azurerm_network_security_group" "nsg01" {
  name                = "nsg-prd-eus-01"
  location            = azurerm_resource_group.rg-pos.location
  resource_group_name = azurerm_resource_group.rg-pos.name

  security_rule {
    name      = "Allow-RDP"
    priority  = 300
    direction = "Inbound"
    access    = "Allow"
    protocol  = "Tcp"

    source_port_range      = "*"
    destination_port_range = "3389"

    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  security_rule {
    name      = "Allow-SSH"
    priority  = 310
    direction = "Inbound"
    access    = "Allow"
    protocol  = "Tcp"

    source_port_range      = "*"
    destination_port_range = "22"

    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  tags = {
    environment = "pos"
    module      = "fundamentals"
    owner       = "ralph.hara"
  }
}

# ============================================================
# ASSOCIATE NSG WITH BOTH SUBNETS
# ============================================================
resource "azurerm_subnet_network_security_group_association" "subnet01_nsg" {
  subnet_id                 = azurerm_subnet.subnet01.id
  network_security_group_id = azurerm_network_security_group.nsg01.id
}

resource "azurerm_subnet_network_security_group_association" "subnet02_nsg" {
  subnet_id                 = azurerm_subnet.subnet02.id
  network_security_group_id = azurerm_network_security_group.nsg01.id
}

# ============================================================
# PUBLIC IP VM01
# ============================================================

resource "azurerm_public_ip" "pip_win01" {
  name                = "pip-prd-eus-win01"
  location            = azurerm_resource_group.rg-pos.location
  resource_group_name = azurerm_resource_group.rg-pos.name

  allocation_method = "Static"
  sku               = "Standard"

  tags = {
    environment = "pos"
    module      = "fundamentals"
    owner       = "ralph.hara"
  }
}

# ============================================================
# NETWORK INTERFACE VM01
# ============================================================

resource "azurerm_network_interface" "nic_win01" {
  name                = "nic-prd-eus-win01"
  location            = azurerm_resource_group.rg-pos.location
  resource_group_name = azurerm_resource_group.rg-pos.name

  ip_configuration {
    name                          = "ipconfig1"
    subnet_id                     = azurerm_subnet.subnet01.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.pip_win01.id
  }

  tags = {
    environment = "pos"
    module      = "fundamentals"
    owner       = "ralph.hara"
  }
}

# ============================================================
# WINDOWS VIRTUAL MACHINE 01
# ============================================================

resource "azurerm_windows_virtual_machine" "vm_win01" {
  name                = "vm-prd-eus-win01"
  computer_name       = "win01"
  resource_group_name = azurerm_resource_group.rg-pos.name
  location            = azurerm_resource_group.rg-pos.location

  size = "Standard_B2als_v2"

  admin_username = "adminuser"
  admin_password = var.admin_password

  network_interface_ids = [
    azurerm_network_interface.nic_win01.id
  ]

  # Security Type = Standard
  secure_boot_enabled = false
  vtpm_enabled        = false

  # Windows Update / Guest Patching
  provision_vm_agent = true
  patch_mode         = "AutomaticByPlatform"

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "MicrosoftWindowsServer"
    offer     = "WindowsServer"
    sku       = "2025-datacenter-azure-edition"
    version   = "latest"
  }

  tags = {
    environment = "pos"
    module      = "fundamentals"
    owner       = "ralph.hara"
  }
}

# ============================================================
# PUBLIC IP VM02
# ============================================================

resource "azurerm_public_ip" "pip_lnx02" {
  name                = "pip-prd-eus-lnx02"
  location            = azurerm_resource_group.rg-pos.location
  resource_group_name = azurerm_resource_group.rg-pos.name

  allocation_method = "Static"
  sku               = "Standard"

  tags = {
    environment = "pos"
    module      = "fundamentals"
    owner       = "ralph.hara"
  }
}

# ============================================================
# NETWORK INTERFACE VM02
# ============================================================

resource "azurerm_network_interface" "nic_lnx02" {
  name                = "nic-prd-eus-lnx02"
  location            = azurerm_resource_group.rg-pos.location
  resource_group_name = azurerm_resource_group.rg-pos.name

  ip_configuration {
    name                          = "ipconfig1"
    subnet_id                     = azurerm_subnet.subnet02.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.pip_lnx02.id
  }

  tags = {
    environment = "pos"
    module      = "fundamentals"
    owner       = "ralph.hara"
  }
}

# ============================================================
# LINUX VIRTUAL MACHINE 02
# ============================================================
resource "azurerm_linux_virtual_machine" "vm_lnx02" {
  name                = "vm-prd-eus-lnx02"
  computer_name       = "lnx02"
  resource_group_name = azurerm_resource_group.rg-pos.name
  location            = azurerm_resource_group.rg-pos.location

  size = "Standard_B2als_v2"

  admin_username                  = "adminuser"
  disable_password_authentication = true

  network_interface_ids = [
    azurerm_network_interface.nic_lnx02.id
  ]

  admin_ssh_key {
    username   = "adminuser"
    public_key = file("~/.ssh/id_ed25519.pub")
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }

  tags = {
    environment = "pos"
    module      = "fundamentals"
    owner       = "ralph.hara"
  }
}

# ============================================================
# STORAGE ACCOUNT
# ============================================================
resource "azurerm_storage_account" "storage01" {
  name                = "stgacctprdeus01"
  resource_group_name = azurerm_resource_group.rg-pos.name
  location            = azurerm_resource_group.rg-pos.location

  account_tier             = "Standard"
  account_replication_type = "LRS"
  account_kind             = "StorageV2"
  access_tier              = "Hot"

  tags = {
    environment = "pos"
    module      = "fundamentals"
    owner       = "ralph.hara"
  }
}

# ============================================================
# AZURE FILE SHARE
# ============================================================
resource "azurerm_storage_share" "fileshare01" {
  name               = "fileshare01"
  storage_account_id = azurerm_storage_account.storage01.id
  access_tier        = "TransactionOptimized"
  quota              = 100
}