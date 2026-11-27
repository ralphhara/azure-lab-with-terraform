output "windows_vm" {
  description = "Windows Virtual Machine connection information"

  value = {
    name      = azurerm_windows_virtual_machine.vm_win01.name
    username  = azurerm_windows_virtual_machine.vm_win01.admin_username
    public_ip = azurerm_public_ip.pip_win01.ip_address
  }
}

output "linux_vm" {
  description = "Linux Virtual Machine connection information"

  value = {
    name      = azurerm_linux_virtual_machine.vm_lnx02.name
    username  = azurerm_linux_virtual_machine.vm_lnx02.admin_username
    public_ip = azurerm_public_ip.pip_lnx02.ip_address
  }
}