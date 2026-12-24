# RHCSA practice lab (archive)

I used this lab to prepare for the RHCSA exam (EX200), which I passed in December 2026. It is kept as an archive. Its successor is the [RHCE lab](../rhce-lab/).

## What it creates

| VM          | VMID | IP            | vCPU | RAM  | Disks         |
| ----------- | ---- | ------------- | ---- | ---- | ------------- |
| `servera` | 201  | 192.168.0.211 | 2    | 4 GB | 20 + 5 + 5 GB |
| `serverb` | 202  | 192.168.0.212 | 2    | 4 GB | 32 + 7 + 6 GB |

Both are RHEL 9 machines cloned from a cloud-init template and adjusted to behave like a regular installation from the DVD. Each has a second network card without an address and two blank disks, for networking and storage exercises.

## Requirements

- RHEL 9 cloud-init template on the node `pve` (VMID 999 by default, set in `templates`)
- Datastore `hdd`, bridge `vmbr0` and the RHEL DVD image set in `iso_file`
- Proxmox VE API token and an SSH key pair

## Usage

Put the variables listed at the top of `main.tf` in `env.txt` (ignored by git), then:

```bash
source env.txt
terraform init
terraform plan
terraform apply
```

Remove the machines with `terraform destroy`.

The default passwords are publicly known training passwords, meant only for an isolated lab.
