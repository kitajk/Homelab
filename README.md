# Homelab

A self-built lab for learning Linux and infrastructure engineering, documented as it grows. The main goal is to back each certification on the roadmap with something real, built with my own hands.

## About me

I am a student working toward a junior Linux / infrastructure role. My current focus is passing the RHCSA exam. I grow the lab in my spare time between studies.

## Current state

As of November 2026: a single flat network, with no managed switch, firewall or VLANs yet.

![Current physical topology](docs/diagrams/current-physical.drawio.svg)

| Component   | Details                                                                                                                            |
| ----------- | ---------------------------------------------------------------------------------------------------------------------------------- |
| Hypervisor  | Proxmox VE on a repurposed desktop                                                                                                 |
| Lab VMs     | 2× RHEL 9.9 (`servera`, `serverb`), built from RHEL cloud images with Terraform; reset via `plan` / `apply` / `destroy` |
| Workstation | Fedora laptop                                                                                                                      |
| Purpose     | RHCSA practice                                                                                                                     |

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

| # | Stage                                         | Status         | Started | Completed |
| - | --------------------------------------------- | -------------- | ------- | --------- |
| 0 | Proxmox                                       | ✅ Done        | 2026-11 | 2026-11   |
| 1 | RHCSA (EX200)                                 | 🔄 In progress | 2026-11 | –        |
| 2 | Network redesign                              | ⏳ Planned     | –      | –        |
| 3 | Automation: Ansible, Podman, Terraform basics | ⏳ Planned     | –      | –        |
| 4 | Microsoft Azure Fundamentals (AZ-900)         | ⏳ Planned     | –      | –        |
| 5 | HashiCorp Terraform Associate                 | ⏳ Planned     | –      | –        |
| 6 | Kubernetes / OpenShift *(scope may change)* | ⏳ Planned     | –      | –        |

<details>
<summary><b>Stage details</b></summary>

**1. RHCSA (EX200)**

- [X] RHEL 9 practice environment on Proxmox
- [ ] Exam passed

**3. Network redesign**

- [ ] Managed switch with VLAN trunk to the main node
- [ ] OPNsense as gateway and firewall; all VM traffic filtered by policy
- [ ] Internal DNS (Technitium)
- [ ] Monitoring (Zabbix)
- [ ] Backups (Proxmox Backup Server, Veeam B&R)

**4. Automation**

- [x] VMs provisioned with Terraform (Proxmox provider + cloud-init)
- [ ] Configuration managed with Ansible roles
- [ ] Services run as Podman containers managed by systemd (Quadlet)

**5–7. Cloud, IaC and containers**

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
| 2026-11 | Proxmox host hardware documented in `hardware.md`           |
| 2026-12 | Lab VMs defined in Terraform (`terraform/proxmox-lab/`)     |
