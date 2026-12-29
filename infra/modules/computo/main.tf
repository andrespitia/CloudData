#IP publica estatica
resource "azurerm_public_ip" "app" {
  name                = "pip-${var.nombre_base}"
  location            = var.region
  resource_group_name = var.grupo_recursos
  allocation_method   = "Static"
  sku                 = "Standard"
  #Nombre DNS estable para el enlace en vivo
  domain_name_label = var.etiqueta_dns
  tags              = var.etiquetas
}

#Tarjeta de red en la subred publica
resource "azurerm_network_interface" "app" {
  name                = "nic-${var.nombre_base}"
  location            = var.region
  resource_group_name = var.grupo_recursos
  tags                = var.etiquetas

  ip_configuration {
    name                          = "interna"
    subnet_id                     = var.subred_publica_id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.app.id
  }
}

#Maquina virtual Linux con Docker-IaaS
resource "azurerm_linux_virtual_machine" "app" {
  name                  = "vm-${var.nombre_base}"
  location              = var.region
  resource_group_name   = var.grupo_recursos
  size                  = var.tamano_vm
  network_interface_ids = [azurerm_network_interface.app.id]

  # Acceso solo con clave SSH
  admin_username                  = var.usuario_admin
  disable_password_authentication = true

  admin_ssh_key {
    username   = var.usuario_admin
    public_key = var.ssh_clave_publica
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "StandardSSD_LRS"
    disk_size_gb         = 30
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }


  custom_data = base64encode(templatefile("${path.module}/cloud-init.yaml", {
    database_url = var.database_url
    imagen_tag   = var.imagen_tag
  }))

  tags = var.etiquetas
}