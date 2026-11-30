# Proxmox host: hardware

_Last updated: 2026-11-30_

## Overview

|                      |                                                                         |
| -------------------- | ----------------------------------------------------------------------- |
| **Role**       | Single-node Proxmox VE lab host                                         |
| **Hypervisor** | Proxmox VE 9.2 on Debian 13 "trixie", kernel 7.0                        |
| **Boot mode**  | Legacy BIOS (the firmware does not boot the installer USB in UEFI mode) |

## Hardware

| Component                    | Details                                                                                 |
| ---------------------------- | --------------------------------------------------------------------------------------- |
| **CPU**                | Intel Core i7-6700, 4 cores / 8 threads, 3.4 GHz (turbo 4.0 GHz), 8 MB L3, VT-x         |
| **Memory**             | 32 GB DDR4 non-ECC (4 × 8 GB), 2133 MT/s                                               |
| **Storage**            | 2 × ~1 TB SATA SSD                                                                     |
| **Storage controller** | Intel H170 SATA AHCI, 6 ports, SATA 6 Gb/s                                              |
| **Network**            | 1 × 1 GbE Intel I219-LM (onboard, in use); 802.11ac Wi-Fi (M.2, not used)              |
| **GPU**                | NVIDIA GeForce GTX 1060 6 GB (not used by the host); Intel HD Graphics 530 (integrated) |
| **Expansion slots**    | 1 × PCIe 3.0 x16 (GPU), 3 × PCIe 3.0 x1 (free)                                        |
