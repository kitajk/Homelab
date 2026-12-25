# Homelab

A self-built lab for learning Linux and infrastructure engineering, documented as it grows. The main goal is to back each certification on the roadmap with something real, built with my own hands.

## About me

I am a student working toward a junior Linux / infrastructure role. I am a Red Hat Certified System Administrator (RHCSA), certified in December 2026 ([verify on Credly](https://www.credly.com/badges/34196d0a-6667-4ee7-9591-856488941db8/public_url)). My current focus is preparing for the RHCE exam while moving the lab step by step toward its target architecture. I grow the lab in my spare time between studies.

## Architecture

The diagram shows the target architecture, which I build step by step (see [Roadmap](#roadmap)). A green check marks what is already in place; blue arrows mark what is planned or in progress. I update the marks as the work gets done.

![Homelab target architecture with build status](docs/diagrams/homelab.png)

As of December 2026 the lab is moving off a single flat network: an OPNsense VM, a managed switch and VLANs 10, 20 and 30 are in place. Only VLAN 30 has machines in it so far. What runs today:

| Component   | Details                                                                                                                            |
| ----------- | ---------------------------------------------------------------------------------------------------------------------------------- |
| Hypervisor  | Proxmox VE on a repurposed desktop ([hardware spec](hardware.md))                                                                  |
| Backup node | Second Proxmox VE host, no VMs yet                                                                                                 |
| Firewall    | OPNsense VM: gateway, firewall and DNS for VLANs 10, 20 and 30                                                                     |
| Switch      | Cisco Catalyst 2960-C; VLAN trunks to both Proxmox hosts, 100 Mb/s to the backup node                                              |
| Storage     | VM disks on an HDD ZFS mirror                                                                                                      |
| Lab VMs     | Ansible controller and four RHEL 9 nodes in VLAN 30, built with Terraform; reset via `destroy` / `apply`                           |
| Workstation | Fedora laptop, connected over Wi-Fi                                                                                                |
| Purpose     | RHCE practice                                                                                                                      |

Terraform labs:

- [RHCE lab](terraform/rhce-lab/): configuration for an Ansible controller and four RHEL 9 nodes in VLAN 30
- [RHCSA lab](terraform/rhcsa-lab/): the two-VM lab I used to prepare for the RHCSA exam, kept as an archive

I keep short notes from the work, including the problems I run into, in the [journal](docs/journal/).

Networks (home and VLANs 10, 20 and 30 are in place; VLAN 50 is configured on the switch but not used yet; the services in VLANs 10, 20 and 50 are planned):

| Network         | VLAN | Subnet         | Purpose                                               |
| --------------- | ---- | -------------- | ----------------------------------------------------- |
| Home            | –   | 192.168.0.0/24 | Uplink, OPNsense WAN, Proxmox and switch management   |
| Windows Servers | 10   | 10.10.10.0/24  | Domain controller, DNS, Windows 11 test workstation   |
| Services        | 20   | 10.10.20.0/24  | Lab services: Zabbix, Gitea, Grafana, Nextcloud       |
| Red Hat lab     | 30   | 10.10.30.0/24  | Ansible controller and RHEL servers for RHCE practice |
| Backup          | 50   | 10.10.50.0/24  | Proxmox Backup Server, Veeam B&R                      |

---

## Roadmap

| # | Stage                                                          | Status         | Started | Completed |
| - | -------------------------------------------------------------- | -------------- | ------- | --------- |
| 0 | Proxmox                                                        | ✅ Done        | 2026-11 | 2026-11   |
| 1 | RHCSA (EX200)                                                  | ✅ Done        | 2026-11 | 2026-12   |
| 2 | Network and Proxmox redesign                                   | 🔄 In progress | 2026-12 | –        |
| 3 | RHCE (EX294) and automation: Ansible, Podman, Terraform basics | 🔄 In progress | 2026-12 | –        |
| 4 | Microsoft Azure Fundamentals (AZ-900)                          | ⏳ Planned     | –      | –        |
| 5 | HashiCorp Terraform Associate                                  | ⏳ Planned     | –      | –        |
| 6 | Kubernetes / OpenShift *(scope may change)*                  | ⏳ Planned     | –      | –        |

<details>
<summary><b>Stage details</b></summary>

**1. RHCSA (EX200)**

- [X] RHEL 9 practice environment on Proxmox
- [X] Exam passed

**2. Network and Proxmox redesign**

- [X] Managed switch with VLAN trunks to both Proxmox nodes
- [X] OPNsense as gateway and firewall for VLANs 10, 20 and 30
- [ ] All VM traffic filtered by policy, including VLAN 50
- [ ] Windows Server domain controller with internal DNS (VLAN 10)
- [ ] Monitoring (Zabbix, Grafana)
- [ ] Self-hosted services (Gitea, Nextcloud)
- [X] HDD ZFS mirror on the main node
- [X] Separate backup node running Proxmox VE
- [ ] Backups in VLAN 50 (Proxmox Backup Server, Veeam B&R)

**3. RHCE (EX294) and automation**

- [ ] RHCE exam passed
- [X] VMs provisioned with Terraform (Proxmox provider + cloud-init)
- [X] Red Hat lab in VLAN 30: Ansible controller and four RHEL servers
- [ ] Configuration managed with Ansible roles
- [ ] Services run as Podman containers managed by systemd (Quadlet)

**4–6. Cloud, IaC and containers**

- [ ] AZ-900 passed
- [ ] Entire lab defined as code; Terraform Associate passed
- [ ] Vanilla Kubernetes cluster
- [ ] OpenShift fundamentals

</details>

---

## Changelog

| Date    | Change                                                                          |
| ------- | ------------------------------------------------------------------------------- |
| 2026-11 | Repurposed desktop set up as a Proxmox VE host                                  |
| 2026-11 | RHEL 9.9 VMs (`servera`, `serverb`) for RHCSA practice                     |
| 2026-11 | Repository created: roadmap and architecture                                    |
| 2026-11 | Proxmox host hardware documented in `hardware.md`                             |
| 2026-12 | Lab VMs defined in Terraform (`terraform/rhcsa-lab/`)                         |
| 2026-12 | RHCSA (EX200) exam passed                                                       |
| 2026-12 | VM disks moved to an HDD ZFS mirror; live disk removal tested, VMs kept running |
| 2026-12 | Second Proxmox VE host set up as the backup node                                |
| 2026-12 | OPNsense firewall VM set up on Proxmox VE                                       |
| 2026-12 | First VLAN created: VLAN 30 for the Red Hat machines used for Ansible practice  |
| 2026-12 | RHCE lab deployed in VLAN 30; OPNsense blocks access to other private networks  |
| 2026-12 | VLAN 10 and VLAN 20 created, no machines in them yet                            |
| 2026-12 | Managed switch configured with VLANs and trunks to both Proxmox hosts           |
