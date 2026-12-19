<p align="center">
  <img src="assets/branding/opencomp-wordmark.svg" alt="OpenComp. Open. Modular. Yours." width="620">
</p>

# OpenComp Arch

**Open. Modular. Yours.**

OpenComp is an x86_64 Linux distribution project, beginning with an Arch-based installable edition using the Niri scrollable-tiling Wayland compositor. Its long-term goal is an independent distribution with its own package infrastructure while keeping the system understandable, modular, and user-controlled.

> **Development status:** early development. The live ISO includes a guided installer and an installed-system setup script, but the image has not yet completed full virtual-machine and real-hardware validation. Do not use this project as your primary operating system.

## Hardware requirements

OpenComp targets 64-bit Intel and AMD desktop and laptop computers.

| Component | Minimum | Recommended |
| --- | --- | --- |
| Processor | 64-bit dual-core Intel or AMD CPU | Modern Intel Core i5 / AMD Ryzen 5 class or better |
| Memory | 4 GB RAM | 8 GB RAM or more |
| Storage | 40 GB free space | 64 GB or larger SSD |
| Display | 1280 × 720 | 1920 × 1080 |
| Network | Internet connection for installation | Wi-Fi or Ethernet |

Four gigabytes is a minimum, not a comfortable multitasking target. Integrated graphics are sufficient for the desktop; a dedicated GPU is not required. Graphics and wireless support depend on Linux driver availability. OpenComp includes a Driver Assistant that detects common hardware and offers conservative driver and firmware recommendations. See [docs/HARDWARE.md](docs/HARDWARE.md).

## Install OpenComp

Build the ISO on Arch Linux or download the development ISO from GitHub Releases. Boot it in UEFI mode, connect to the internet, then launch **Install OpenComp** from the welcome screen or application launcher.

The installer launches Archinstall's guided text interface. You choose the destination disk, partitioning, bootloader, account, and base profile. The installer does not select or erase a disk automatically. Choosing an erase-entire-disk layout deletes data on that disk. The first version does not provide a tested one-click Windows dual-boot flow.

After the base install and first boot, connect to the internet and run:

~~~bash
git clone https://github.com/VanillaAreux/OpenComp-Arch.git
cd OpenComp-Arch
sudo ./scripts/install-system.sh
~~~

This installs Niri, Waybar, Fuzzel, Foot, Mako, OCM, and an original OpenComp app suite: **Home**, **Settings**, **Store**, **Monitor**, and **Notes**. Home is the app hub; Settings controls GTK dark preference and opens device tools; Store searches Arch repositories and starts authorized installs; Monitor reports load, memory, storage, and uptime; Notes saves local Markdown files. A curated set of upstream apps is also included: Firefox, Dolphin, Kate, Loupe, MPV, Evince, File Roller, Calculator, Calendar, Clocks, Disk Utility, System Monitor, audio controls, and Bluetooth management. GTK and Qt applications receive coordinated dark styling, Papirus icons, and the OpenComp Ember panel accent. See [docs/INSTALLING.md](docs/INSTALLING.md).

## Project goals

- A polished Niri Wayland desktop with a coordinated dark application theme and the OpenComp Ember accent.
- A reproducible Archiso-based installation image for Intel and AMD x86_64 desktop and laptop PCs.
- Safe, reversible desktop customization through **OpenComp Module Manager (OCM)**.
- A future independent software package manager, **OCPKG**.
- Clear separation between the OS foundation, software installation, and user customization.

## Architecture

| Project | Responsibility |
| --- | --- |
| OpenComp Core | Base operating system, boot, services, and system defaults |
| Niri | Scrollable-tiling Wayland compositor and window management |
| OCM | Declarative, user-scoped desktop customization bundles (.ocm) |
| OCPKG | Future package manager for actual software |
| Module Library | Distribution and discovery of signed OCM bundles |

OCM modules are not Linux kernel modules and are not software packages. They describe approved settings and assets. They do not run arbitrary scripts, access the network, or make system-wide changes.

## OpenComp Module Manager

OCM can validate and inspect ZIP-compatible .ocm files, create archives, show transaction history, and roll back prior settings. Its original appearance adapter is KDE-oriented; a Niri-specific settings adapter is still needed before OCM can manage Niri appearance and keybindings.

## Build the development ISO

~~~bash
sudo pacman -Syu --needed archiso git rust
git clone https://github.com/VanillaAreux/OpenComp-Arch.git
cd OpenComp-Arch
./scripts/check-profile.sh
sudo ./scripts/build-iso.sh
~~~

The ISO is written to out/. See [docs/BUILDING.md](docs/BUILDING.md). GitHub Actions publishes a direct ISO release asset. A successful build is not the same as a successful virtual-machine or hardware install test.

## License

Original OpenComp code is licensed under **GNU GPL version 3**. Third-party components retain their own licenses.
