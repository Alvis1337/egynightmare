terraform {
  required_providers {
    proxmox = {
      source = "bpg/proxmox"
    }
    random = {
      source = "hashicorp/random"
    }
  }
}

resource "random_id" "mac" {
  count       = var.vm_count
  byte_length = 3
}

resource "proxmox_virtual_environment_vm" "win" {
  count     = var.vm_count
  name      = "win-bot-${count.index + 1}"
  node_name = var.target_node

  clone {
    vm_id = var.windows_template_id
  }

  cpu {
    cores = 4
  }

  memory {
    dedicated = 8192
  }

  agent {
    enabled = true
  }

  bios    = "ovmf"
  machine = "q35"

  disk {
    datastore_id = "local-lvm"
    interface    = "scsi0"
    size         = 100
  }

  network_device {
    bridge = "vmbr0"
    model  = "virtio"
    mac_address = format("52:54:00:%s:%s:%s",
      substr(random_id.mac[count.index].hex, 0, 2),
      substr(random_id.mac[count.index].hex, 2, 2),
      substr(random_id.mac[count.index].hex, 4, 2)
    )
  }

  initialization {
    user_data_file_id = "local:snippets/windows-cloud-init.yaml"
  }

  lifecycle {
    ignore_changes = [
      network_device,
    ]
  }
}
