variable "templates" {
  description = "VMID of the RHEL cloud-init template on each node"
  type        = map(number)
  default = {
    pve = 999 # rhel9-cloud-template
  }
}

variable "vms" {
  description = "Lab VMs. disks maps interface => size in GB (virtio0 is the OS disk)"
  type = map(object({
    vm_id  = number
    node   = string
    ip     = string
    cores  = number
    memory = number
    disks  = map(number)
  }))
  default = {
    servera = {
      vm_id  = 201
      node   = "pve"
      ip     = "192.168.0.211"
      cores  = 2
      memory = 4096
      disks  = { virtio0 = 20, virtio1 = 5, virtio2 = 5 }
    }
    serverb = {
      vm_id  = 202
      node   = "pve"
      ip     = "192.168.0.212"
      cores  = 2
      memory = 4096
      disks  = { virtio0 = 32, virtio1 = 7, virtio2 = 6 }
    }
  }
}

variable "gateway" {
  description = "Default IPv4 gateway for the lab network"
  type        = string
  default     = "192.168.0.1"
}

variable "iso_file" {
  description = "RHEL DVD image attached to every VM as the package source"
  type        = string
  default     = "local:iso/rhel-9.6-x86_64-dvd.iso"
}

variable "ssh_public_keys" {
  description = "Public keys authorized for vm_user (also used by the provisioner)"
  type        = list(string)
}

variable "ssh_private_key_file" {
  description = "Path to the private key matching ssh_public_keys, used by the provisioner"
  type        = string
}

# The default passwords below are publicly known training passwords,
# meant only for an isolated practice lab. Never use them anywhere else.
variable "vm_password" {
  description = "Password for vm_user"
  type        = string
  sensitive   = true
  default     = "student"
}

variable "root_password" {
  description = "Root password ('redhat' by Red Hat training convention)"
  type        = string
  sensitive   = true
  default     = "redhat"
}

variable "root_ssh_password_login" {
  description = "true mirrors Anaconda's \"Allow root SSH login with password\"; false keeps the RHEL 9 default (prohibit-password)"
  type        = bool
  default     = true
}

variable "base_packages" {
  description = "Packages installed from the DVD that a standard RHEL server install provides"
  type        = list(string)
  default = [
    "firewalld",
    "vim-enhanced",
    "bash-completion",
    "man-db",
    "man-pages",
    "policycoreutils-python-utils", # semanage
    "NetworkManager-tui",           # nmtui
    "chrony",
    "tuned",
    "lvm2",
    "tar",
    "bzip2",
    "gzip",
    "psmisc",
  ]
}

variable "vm_user" {
  description = "Unprivileged user created on every VM (member of wheel)"
  type        = string
  default     = "student"
}
