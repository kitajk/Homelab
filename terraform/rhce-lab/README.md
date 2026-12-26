# RHCE practice lab

Terraform configuration for practising for the RHCE exam (EX294) on RHEL 9: one Ansible controller and four managed nodes on Proxmox VE.

## What it creates

| VM                     | VMID | IP          | vCPU | RAM  | Disks         |
| ---------------------- | ---- | ----------- | ---- | ---- | ------------- |
| `ansible-controller` | 210  | 10.10.30.10 | 2    | 4 GB | 20 GB         |
| `servera`            | 220  | 10.10.30.20 | 2    | 3 GB | 20 + 5 + 5 GB |
| `serverb`            | 230  | 10.10.30.30 | 2    | 3 GB | 20 + 5 + 5 GB |
| `serverc`            | 240  | 10.10.30.40 | 2    | 3 GB | 20 + 5 + 5 GB |
| `serverd`            | 250  | 10.10.30.50 | 2    | 3 GB | 20 + 5 + 5 GB |

All machines are in VLAN 30 (10.10.30.0/24, gateway and DNS 10.10.30.254, domain `lab.internal`). They know each other by name through `/etc/hosts`.

`ansible-controller` also has a DVD drive with the RHEL 9.9 DVD image. The image is only attached, not mounted or configured as a repository.

Ansible, the automation account, SSH keys between the machines and package repositories are not configured on purpose. Setting them up is part of the practice.

## Requirements

- RHEL 9 cloud-init template with VMID 302 on the node `pve`, with an OS disk of at most 20 GB
- RHEL 9.9 DVD image on the Proxmox host, `local:iso/rhel-9.9-x86_64-dvd.iso` by default (variable `iso_file`)
- Datastore `hdd` and a VLAN-aware bridge `vmbr0`
- Route from the workstation to VLAN 30, with SSH allowed by the firewall
- Proxmox VE API token and an SSH key pair

## Usage

```bash
cp env.example env.txt    # fill in the values; env.txt is ignored by git
source env.txt
terraform init
terraform plan
terraform apply
```

Remove the machines with `terraform destroy`.

The default passwords are publicly known training passwords, meant only for an isolated lab.
