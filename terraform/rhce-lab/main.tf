# RHCE (EX294) practice lab on Proxmox VE.
#
# Clones a RHEL 9 cloud-init template into one Ansible controller and four managed
# nodes in the lab VLAN, then prepares them for practice (see terraform_data.provision).
# Ansible itself, the automation account, SSH keys between the machines and package
# repositories are left out on purpose: setting them up is part of the practice.
#
# Required environment: see env.example.

resource "proxmox_virtual_environment_vm" "lab" {
  for_each  = var.vms
  vm_id     = each.value.vm_id
  name      = each.key
  node_name = each.value.node

  machine         = "q35"
  bios            = "seabios"
  scsi_hardware   = "virtio-scsi-single"
  stop_on_destroy = true

  operating_system {
    type = "l26"
  }

  clone {
    datastore_id = "hdd"
    vm_id        = var.templates[each.value.node]
    full         = true
  }

  cpu {
    sockets = 1
    cores   = each.value.cores
    type    = "host"
  }

  memory {
    dedicated = each.value.memory
  }

  # scsi0 is the OS disk cloned from the template; the managed nodes also get
  # blank disks for storage exercises (partitions, LVM).
  dynamic "disk" {
    for_each = each.value.disks
    content {
      datastore_id = "hdd"
      interface    = disk.key
      size         = disk.value
      discard      = "on"
      iothread     = true
      file_format  = "raw"
    }
  }

  boot_order = ["scsi0"]

  # RHEL DVD, only on machines with dvd = true. q35 supports just ide0 and ide2,
  # and ide2 is the default place for the cloud-init drive.
  dynamic "cdrom" {
    for_each = each.value.dvd ? [var.iso_file] : []
    content {
      interface = "ide0"
      file_id   = cdrom.value
    }
  }

  # vmbr0 has to be VLAN-aware on the Proxmox host for the tag to work.
  network_device {
    bridge   = "vmbr0"
    model    = "virtio"
    vlan_id  = var.vlan_id
    firewall = true
  }

  agent {
    enabled = false
  }

  # Creates the cloud-init drive, required for the first boot (network, user, SSH key).
  initialization {
    datastore_id = "hdd"
    # The provider defaults to true, which makes cloud-init run a full `dnf upgrade`
    # on first boot. The machines have no repositories configured, so it is disabled.
    upgrade = false
    dns {
      domain  = var.domain
      servers = var.dns_servers
    }
    ip_config {
      ipv4 {
        address = "${each.value.ip}/24"
        gateway = var.gateway
      }
    }
    user_account {
      username = var.vm_user
      password = var.vm_password
      keys     = var.ssh_public_keys
    }
  }
}

# Prepares a freshly cloned machine: /etc/hosts, passwords, sudo and sshd.
# The workstation needs a route to the lab VLAN and SSH access to every machine.
# Connects with the private key file, not ssh-agent: after a workstation reboot the agent
# is socket-activated by the first apply, and a connection opened while it is still
# starting fails every retry until the timeout. Re-runs whenever the VM or the script
# changes; the script lists all machines, so adding one re-runs it on each of them.
resource "terraform_data" "provision" {
  for_each = var.vms

  triggers_replace = {
    vm     = proxmox_virtual_environment_vm.lab[each.key].id
    script = local.provision_script
  }

  connection {
    type        = "ssh"
    host        = each.value.ip
    user        = var.vm_user
    agent       = false
    private_key = file(pathexpand(var.ssh_private_key_file))
    timeout     = "10m"
  }

  # The rendered script contains passwords, so it goes to the 0700 home directory, not /tmp.
  provisioner "file" {
    content     = local.provision_script
    destination = "/home/${var.vm_user}/.lab-provision.sh"
  }

  # After the first run sudo requires a password (stock RHEL behaviour), so it is fed
  # via stdin (sudo -S). On the first run cloud-init's NOPASSWD rule still applies.
  provisioner "file" {
    content     = "${var.vm_password}\n"
    destination = "/home/${var.vm_user}/.lab-sudo-pw"
  }

  provisioner "remote-exec" {
    inline = [
      "sudo -S -p '' bash ~/.lab-provision.sh < ~/.lab-sudo-pw; rc=$?; rm -f ~/.lab-provision.sh ~/.lab-sudo-pw; exit $rc",
    ]
  }
}

locals {
  provision_script = templatefile("${path.module}/scripts/provision.sh.tftpl", {
    hosts         = { for name, vm in var.vms : name => vm.ip }
    domain        = var.domain
    user          = var.vm_user
    user_password = var.vm_password
    root_password = var.root_password
  })
}
