terraform {
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "~> 0.124.0"
    }

    http = {
      source  = "hashicorp/http"
      version = "~> 3.5"
    }
  }
}

provider "proxmox" {
  endpoint  = var.proxmox_endpoint
  api_token = var.proxmox_api_token
  insecure  = true
}

data "http" "github_ssh_keys" {
  url = "https://github.com/jazon0.keys"
}

resource "proxmox_virtual_environment_vm" "test" {
  name      = "terraform-test"
  node_name = "pve"

  vga {
    type = "std"
  }

  clone {
    vm_id = 9001
  }

  cpu {
    cores = 2
  }

  memory {
    dedicated = 2048
  }

  network_device {
    bridge = "vmbr0"
  }

  initialization {
    datastore_id = "local-lvm"

    ip_config {
      ipv4 {
        address = "dhcp"
      }
    }

    user_account {
      username = "ubuntu"
      password = var.vm_password

      keys = [
        for key in split("\n", trimspace(data.http.github_ssh_keys.response_body)) :
        key if key != ""
      ]
    }
  }
}

