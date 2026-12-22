# Homelab

A self-built lab for learning Linux and infrastructure engineering, documented as it grows. The main goal is to back each certification on the roadmap with something real, built with my own hands.

## About me

I am a student working toward a junior Linux / infrastructure role. I am a Red Hat Certified System Administrator (RHCSA), certified in December 2026 ([verify on Credly](https://www.credly.com/badges/34196d0a-6667-4ee7-9591-856488941db8/public_url)). My current focus is preparing for the RHCE exam while moving the lab step by step toward its target architecture. I grow the lab in my spare time between studies.

## Current state

As of December 2026: a single flat network, with no managed switch, firewall or VLANs yet.

![Current physical topology](docs/diagrams/current-physical.drawio.svg)

| Component   | Details                                                                                                                            |
| ----------- | ---------------------------------------------------------------------------------------------------------------------------------- |
| Hypervisor  | Proxmox VE on a repurposed desktop                                                                                                 |
| Storage     | VM disks on an HDD ZFS mirror; tested by unplugging one disk while the VMs were running                                            |
| Lab VMs     | 2× RHEL 9.9 (`servera`, `serverb`), built from RHEL cloud images with Terraform; reset via `plan` / `apply` / `destroy` |
| Workstation | Fedora laptop                                                                                                                      |
| Purpose     | RHCE practice                                                                                                                      |

---

## Target architecture

Planned, not built yet. Built step by step during the journey (see [Roadmap](#roadmap)).

![Target architecture (planned)](docs/diagrams/target-physical.drawio.svg)

| Network    | VLAN | Subnet         | Purpose                              |
| ---------- | ---- | -------------- | ------------------------------------ |
| Home       | –   | 192.168.0.0/24 | Uplink, OPNsense WAN                 |
| Management | 10   | 10.10.10.0/24  | Proxmox, switch, firewall management |
| Servers    | 20   | 10.10.20.0/24  | Lab services: DNS, monitoring, apps  |
| Kubernetes | 30   | 10.10.30.0/24  | Kubernetes / OpenShift cluster       |

---

## Roadmap

| # | Stage                                                          | Status         | Started  | Completed |
| - | -------------------------------------------------------------- | -------------- | -------- | --------- |
| 0 | Proxmox                                                        | ✅ Done        | 2026-11  | 2026-11   |
| 1 | RHCSA (EX200)                                                  | ✅ Done        | 2026-11  | 2026-12   |
| 2 | Network and Proxmox redesign                                   | 🔄 In progress | 2026-12  | –        |
| 3 | RHCE (EX294) and automation: Ansible, Podman, Terraform basics | 🔄 In progress | 2026-12  | –        |
| 4 | Microsoft Azure Fundamentals (AZ-900)                          | ⏳ Planned     | –       | –        |
| 5 | HashiCorp Terraform Associate                                  | ⏳ Planned     | –       | –        |
| 6 | Kubernetes / OpenShift *(scope may change)*                  | ⏳ Planned     | –       | –        |

<details>
<summary><b>Stage details</b></summary>

**1. RHCSA (EX200)**

- [X] RHEL 9 practice environment on Proxmox
- [X] Exam passed

**2. Network and Proxmox redesign**

- [ ] Managed switch with VLAN trunk to the main node
- [ ] OPNsense as gateway and firewall; all VM traffic filtered by policy
- [ ] Internal DNS (Technitium)
- [ ] Monitoring (Zabbix)
- [X] HDD ZFS mirror on the main node
- [ ] Separate backup node running Proxmox VE
- [ ] Backups (Proxmox Backup Server, Veeam B&R)

**3. RHCE (EX294) and automation**

- [ ] RHCE exam passed
- [X] VMs provisioned with Terraform (Proxmox provider + cloud-init)
- [ ] Configuration managed with Ansible roles
- [ ] Services run as Podman containers managed by systemd (Quadlet)

**4–6. Cloud, IaC and containers**

- [ ] AZ-900 passed
- [ ] Entire lab defined as code; Terraform Associate passed
- [ ] Vanilla Kubernetes cluster in VLAN 30
- [ ] OpenShift fundamentals

</details>

---

## Changelog

| Date    | Change                                                      |
| ------- | ----------------------------------------------------------- |
| 2026-11 | Repurposed desktop set up as a Proxmox VE host              |
| 2026-11 | RHEL 9.9 VMs (`servera`, `serverb`) for RHCSA practice |
| 2026-11 | Repository created: roadmap and architecture                |
| 2026-11 | Proxmox host hardware documented in `hardware.md`         |
| 2026-12 | Lab VMs defined in Terraform (`terraform/proxmox-lab/`)   |
| 2026-12 | RHCSA (EX200) exam passed                                   |
| 2026-12 | VM disks moved to an HDD ZFS mirror; live disk removal tested, VMs kept running |
