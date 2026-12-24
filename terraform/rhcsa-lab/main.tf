# RHCSA practice lab on Proxmox VE.
#
# Clones a RHEL 9 cloud-init template into a set of VMs, then provisions them
# to behave like a regular installation from the DVD (see terraform_data.provision).
#
# Required environment (e.g. kept in a git-ignored env file and loaded with `source`):
#
#   export PROXMOX_VE_ENDPOINT="https://<proxmox-host>:8006"
#   export PROXMOX_VE_API_TOKEN='root@pam!terraform=<token-uuid>'
#   export PROXMOX_VE_INSECURE=true   # Proxmox ships a self-signed certificate
#   export TF_VAR_ssh_public_keys='["ssh-ed25519 AAAA... user@host"]'
#   export TF_VAR_ssh_private_key_file="$HOME/.ssh/<private-key>"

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
    vm_id = var.templates[each.value.node]
    full  = true
  }

  cpu {
    sockets = 1
    cores   = each.value.cores
    type    = "host"
  }

  memory {
    dedicated = each.value.memory
  }

  # virtio0 is the OS disk cloned from the template; the rest are blank disks
  # for partitioning / LVM / Stratis exercises.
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

  boot_order = ["virtio0"]

  # RHEL DVD used as the local BaseOS/AppStream repository; shows up as /dev/sr1.
  # ide2 is taken by the cloud-init drive (/dev/sr0).
  cdrom {
    interface = "ide3"
    file_id   = var.iso_file
  }

  network_device {
    bridge   = "vmbr0"
    model    = "virtio"
    firewall = true
  }

  # Second NIC for networking exercises (nmcli, teaming/bonding). Left without any
  # address or connection profile inside the guest, see provision.sh.tftpl.
  network_device {
    bridge   = "vmbr0"
    model    = "virtio"
    firewall = true
  }

  agent {
    enabled = false
  }

  # Creates the cloud-init drive on ide2 (/dev/sr0). Required for first boot
  # (network, user, SSH key); the guest hides it afterwards, see provision.sh.tftpl.
  initialization {
    datastore_id = "hdd"
    # The provider defaults to true, which makes cloud-init run a full `dnf upgrade`
    # on first boot; the provisioner waits for cloud-init, so that stalls it.
    # Packages come from the DVD instead.
    upgrade = false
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

# Turns a cloud image into something that looks like a DVD install: base packages,
# man pages, passwords, sudo and sshd defaults as set by Anaconda.
# Connects with the private key file, not ssh-agent: after a workstation reboot the agent
# is socket-activated by the first apply, and a connection opened while it is still
# starting fails every retry until the timeout. Re-runs whenever the VM or the script changes.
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
    packages                = join(" ", var.base_packages)
    user                    = var.vm_user
    user_password           = var.vm_password
    root_password           = var.root_password
    root_ssh_password_login = var.root_ssh_password_login
  })
}
