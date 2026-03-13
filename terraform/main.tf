# ─────────────────────────────────────────
# 1. RESOURCE GROUP
# Like a folder that holds everything
# ─────────────────────────────────────────
resource "azurerm_resource_group" "rg" {
  name     = "${var.prefix}-rg"
  location = var.location
}

# ─────────────────────────────────────────
# 2. VIRTUAL NETWORK (the private road)
# So your VMs can talk to each other
# ─────────────────────────────────────────
resource "azurerm_virtual_network" "vnet" {
  name                = "${var.prefix}-vnet"
  address_space       = ["10.0.0.0/16"]
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  subnet {
    name             = "${var.prefix}-subnet"
    address_prefix  = "10.0.1.0/24"
  }
}

# ─────────────────────────────────────────
# 3. FRONTEND VM (React + Nginx)
# ─────────────────────────────────────────

# Public IP so users can reach your frontend
resource "azurerm_public_ip" "frontend_ip" {
  name                = "${var.prefix}-frontend-ip"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

# Network card for the frontend VM
resource "azurerm_network_interface" "frontend_nic" {
  name                = "${var.prefix}-frontend-nic"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  ip_configuration {
    name                          = "frontend-ipconfig"
    subnet_id                     = azurerm_virtual_network.vnet.subnet.*.id[0]
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.frontend_ip.id
  }
}

# The actual Frontend VM
resource "azurerm_linux_virtual_machine" "frontend_vm" {
  name                = "${var.prefix}-frontend-vm"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  size                = "Standard_B2s_v2"   # Small cheap VM, good for learning
  admin_username      = var.admin_username
  admin_password      = var.admin_password
  disable_password_authentication = false

  network_interface_ids = [azurerm_network_interface.frontend_nic.id]

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  # Ubuntu 20.04 Linux OS
  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-focal"
    sku       = "20_04-lts"
    version   = "latest"
  }

  # Auto-install Nginx when VM starts
  custom_data = base64encode(<<-EOF
    #!/bin/bash
    apt-get update
    apt-get install -y nginx
    systemctl enable nginx
    systemctl start nginx
  EOF
  )
}

# ─────────────────────────────────────────
# 4. BACKEND VM (Python FastAPI)
# ─────────────────────────────────────────

resource "azurerm_public_ip" "backend_ip" {
  name                = "${var.prefix}-backend-ip"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_network_interface" "backend_nic" {
  name                = "${var.prefix}-backend-nic"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  ip_configuration {
    name                          = "backend-ipconfig"
    subnet_id                     = azurerm_virtual_network.vnet.subnet.*.id[0]
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.backend_ip.id
  }
}

resource "azurerm_linux_virtual_machine" "backend_vm" {
  name                = "${var.prefix}-backend-vm"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  size                = "Standard_B2s_v2"
  admin_username      = var.admin_username
  admin_password      = var.admin_password
  disable_password_authentication = false

  network_interface_ids = [azurerm_network_interface.backend_nic.id]

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-focal"
    sku       = "20_04-lts"
    version   = "latest"
  }

  # Auto-install Python + dependencies when VM starts
  custom_data = base64encode(<<-EOF
    #!/bin/bash
    apt-get update
    apt-get install -y python3 python3-pip
  EOF
  )
}

# ─────────────────────────────────────────
# 5. AZURE SQL DATABASE
# Where todos get saved
# ─────────────────────────────────────────

# resource "azurerm_mssql_server" "sql_server" {
#  name                         = "${var.prefix}-sqlserver-001"
#  resource_group_name          = azurerm_resource_group.rg.name
#  location                     = azurerm_resource_group.rg.location
#  version                      = "12.0"
#  administrator_login          = var.sql_admin
#  administrator_login_password = var.sql_password
#}

# resource "azurerm_mssql_database" "sql_db" {
#  name      = "tododb"
#  server_id = azurerm_mssql_server.sql_server.id
#  sku_name  = "Basic"   # Cheapest option, perfect for learning
#}

# Allow Azure services (like your VMs) to access the SQL server
# resource "azurerm_mssql_firewall_rule" "allow_azure" {
#  name             = "AllowAzureServices"
#  server_id        = azurerm_mssql_server.sql_server.id
#  start_ip_address = "0.0.0.0"
#  end_ip_address   = "0.0.0.0"
#}