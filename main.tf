variable "target_node" {
  description = "Proxmox node to deploy VMs to"
  type        = string
  default     = "pve-node1"
}

variable "pm_password" {
  description = "Proxmox API password"
  type        = string
  sensitive   = true
}

variable "pm_host" {
  description = "Proxmox API host URL"
  type        = string
  default     = "https://proxmox.example.com:8006/api2/json"
}

variable "ubuntu_template_id" {
  description = "Proxmox VM ID of Ubuntu template"
  type        = number
  default     = 9000
}

variable "windows_template_id" {
  description = "Proxmox VM ID of Windows template"
  type        = number
  default     = 9001
}

module "windows_bots" {
  source              = "./modules/windows"
  target_node         = var.target_node
  vm_count            = 8
  windows_template_id = var.windows_template_id
}

output "nfs_server_name" {
  value       = proxmox_virtual_environment_vm.nfs.name
  description = "NFS server VM name"
}

output "windows_bot_names" {
  value       = module.windows_bots.vm_names
  description = "List of Windows bot VM names"
}

output "windows_bot_mac_addresses" {
  value       = module.windows_bots.mac_addresses
  description = "MAC addresses assigned to each Windows bot"
}

