variable "target_node" {}

variable "vm_count" {
  default = 8
}

variable "windows_template_id" {
  description = "Proxmox VM ID of Windows template"
  type        = number
}

