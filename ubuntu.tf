resource "proxmox_virtual_environment_vm" "nfs" {
  name      = "nfs-server"
  node_name = var.target_node

  clone {
    vm_id = var.ubuntu_template_id
  }

  cpu {
    cores = 2
  }

  memory {
    dedicated = 2048
  }

  agent {
    enabled = true
  }

  disk {
    datastore_id = "local-lvm"
    interface    = "scsi0"
    size         = 50
  }

  network_device {
    bridge = "vmbr0"
    model  = "virtio"
  }

  initialization {
    ip_config {
      ipv4 {
        address = "dhcp"
      }
    }

    user_data_file_id = "local:snippets/nfs-cloud-init.yaml"
  }

  lifecycle {
    ignore_changes = [
      network_device,
    ]
  }
}
