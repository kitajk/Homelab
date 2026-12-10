terraform {
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "~> 0.73"
    }
  }
}

# Endpoint and API token are read from PROXMOX_VE_* environment variables (see main.tf).
provider "proxmox" {
  # Everything used here goes through the API; keep the provider off ssh-agent.
  ssh {
    agent = false
  }
}
