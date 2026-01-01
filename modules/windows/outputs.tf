
output "vm_names" {
  value       = proxmox_virtual_environment_vm.win[*].name
  description = "Names of all Windows bot VMs"
}

output "mac_addresses" {
  value = [
    for i in range(var.vm_count) : format("52:54:00:%s:%s:%s",
      substr(random_id.mac[i].hex, 0, 2),
      substr(random_id.mac[i].hex, 2, 2),
      substr(random_id.mac[i].hex, 4, 2)
    )
  ]
  description = "MAC addresses of all Windows bot VMs"
}

output "vm_ids" {
  value       = proxmox_virtual_environment_vm.win[*].id
  description = "Proxmox VM IDs"
}

