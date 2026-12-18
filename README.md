<p align="center">
  <img src="assets/branding/opencomp-wordmark.svg" alt="OpenComp. Open. Modular. Yours." width="620">
</p>

# OpenComp Arch

**Open. Modular. Yours.**

OpenComp is an x86_64 Linux distribution project, beginning with an Arch-based installable edition with KDE Plasma on Wayland. Its long-term goal is an independent distribution with its own package infrastructure while keeping the system understandable, modular, and user-controlled.

> **Development status:** early development. The live ISO includes a guided installer and an installed-system setup script. The ISO and the MSI GF63 11SC have not yet been boot- or install-tested. Do not use this project as your primary operating system.

## Hardware requirements

Minimum: a 64-bit Intel Core i3-class or AMD equivalent dual-core CPU, 4 GB RAM, 40 GB free storage, 1280 × 720 display, and internet access for installation.

Recommended: Core i5 / Ryzen 5 class CPU, 8 GB RAM or more, and a 64 GB or larger SSD. Four gigabytes is a minimum, not a comfortable multitasking target. See [docs/HARDWARE.md](docs/HARDWARE.md).

The initial laptop target is the MSI GF63 Thin 11SC with Intel CPU, GTX 1650, and Intel AX201 Wi-Fi. Hardware details vary by regional SKU. The setup script detects the actual GPU and only installs the `nvidia-open` driver for GTX 1650 / TU117 hardware.

## Install OpenComp

Build the ISO on Arch Linux or download the development ISO artifact from GitHub Actions. Boot it in UEFI mode, connect to the internet, then launch **Install OpenComp** from the welcome screen or application menu.

The installer launches Archinstall's guided text interface. You choose the disk, partitioning, bootloader, account, and KDE Plasma profile. The installer does not select or erase a disk automatically. Choosing an erase-entire-disk layout deletes data on that disk. The first version does not provide a tested one-click Windows dual-boot flow.

After the base install and first boot, connect to the internet and run:

~~~bash
git clone https://github.com/VanillaAreux/OpenComp-Arch.git
cd OpenComp-Arch
sudo ./scripts/install-system.sh
~~~

This installs the OpenComp Ember identity, OCM, and laptop support services. On the MSI GTX 1650 configuration it installs the current NVIDIA open kernel modules and PRIME support. See [docs/INSTALLING.md](docs/INSTALLING.md).

## Project goals

- A polished KDE Plasma desktop with the OpenComp Ember orange accent.
- A reproducible Archiso-based installation image for Intel and AMD x86_64 PCs.
- Safe, reversible desktop customization through **OpenComp Module Manager (OCM)**.
- A future independent software package manager, **OCPKG**.
- Clear separation between the OS foundation, software installation, and user customization.

## Architecture

| Project | Responsibility |
| --- | --- |
| OpenComp Core | Base operating system, boot, services, updates, and system defaults |
| OCM | Declarative, user-scoped desktop customization bundles (.ocm) |
| OCPKG | Future package manager for actual software |
| Module Library | Distribution and discovery of signed OCM bundles |

OCM modules are not Linux kernel modules and are not software packages. They describe approved settings and assets. They do not run arbitrary scripts, access the network, or make system-wide changes.

## OpenComp Module Manager

OCM can validate and inspect ZIP-compatible .ocm files, create archives, apply the initial KDE appearance allowlist, show transaction history, and roll back prior settings. The first apply adapter supports the KDE color scheme and icon theme. It writes a before-and-after journal, attempts automatic rollback on failure, and preserves later manual edits.

## Build the development ISO

~~~bash
sudo pacman -Syu --needed archiso git rust
git clone https://github.com/VanillaAreux/OpenComp-Arch.git
cd OpenComp-Arch
./scripts/check-profile.sh
sudo ./scripts/build-iso.sh
~~~

The ISO is written to out/. See [docs/BUILDING.md](docs/BUILDING.md). The GitHub Actions workflow builds the ISO in an Arch Linux container and uploads it as an artifact. A successful build is not the same as a successful virtual-machine or hardware install test.

## License

Original OpenComp code is licensed under **GNU GPL version 3 or (at your option) any later version**. Third-party components retain their own licenses.
