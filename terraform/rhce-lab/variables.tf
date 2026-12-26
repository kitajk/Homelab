variable "templates" {
  description = "VMID of the RHEL 9 cloud-init template on each node"
  type        = map(number)
  default = {
    pve = 302
  }
}

variable "vms" {
  description = "Lab VMs. disks maps interface => size in GB (scsi0 is the OS disk); dvd attaches iso_file"
  type = map(object({
    vm_id  = number
    node   = string
    ip     = string
    cores  = number
    memory = number
    disks  = map(number)
    dvd    = optional(bool, false)
  }))
  default = {
    ansible-controller = {
      vm_id  = 210
      node   = "pve"
      ip     = "10.10.30.10"
      cores  = 2
      memory = 4096
      disks  = { scsi0 = 20 }
      dvd    = true
    }
    servera = {
      vm_id  = 220
      node   = "pve"
      ip     = "10.10.30.20"
      cores  = 2
      memory = 3072
      disks  = { scsi0 = 20, scsi1 = 5, scsi2 = 5 }
    }
    serverb = {
      vm_id  = 230
      node   = "pve"
      ip     = "10.10.30.30"
      cores  = 2
      memory = 3072
      disks  = { scsi0 = 20, scsi1 = 5, scsi2 = 5 }
    }
    serverc = {
      vm_id  = 240
      node   = "pve"
      ip     = "10.10.30.40"
      cores  = 2
      memory = 3072
      disks  = { scsi0 = 20, scsi1 = 5, scsi2 = 5 }
    }
    serverd = {
      vm_id  = 250
      node   = "pve"
      ip     = "10.10.30.50"
      cores  = 2
      memory = 3072
      disks  = { scsi0 = 20, scsi1 = 5, scsi2 = 5 }
    }
  }
}

variable "vlan_id" {
  description = "VLAN tag of the lab network, set on the network card of every VM"
  type        = number
  default     = 30
}

variable "gateway" {
  description = "Default IPv4 gateway for the lab network"
  type        = string
  default     = "10.10.30.254"
}

variable "dns_servers" {
  description = "DNS servers for the lab VMs"
  type        = list(string)
  default     = ["10.10.30.254"]
}

variable "domain" {
  description = "DNS domain of the lab, used as the search domain and in /etc/hosts"
  type        = string
  default     = "lab.internal"
}

variable "iso_file" {
  description = "RHEL DVD image attached to the VMs with dvd = true"
  type        = string
  default     = "local:iso/rhel-9.9-x86_64-dvd.iso"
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

variable "vm_user" {
  description = "Unprivileged user created on every VM (member of wheel)"
  type        = string
  default     = "student"
}
