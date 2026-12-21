<p align="center">
  <img src="assets/branding/opencomp-wordmark.svg" alt="OpenComp. Open. Modular. Yours." width="620">
</p>

# OpenComp Arch

**Open. Modular. Yours.**

OpenComp is an x86_64 Linux distribution project, beginning with an Arch-based installable edition using the KDE Plasma Wayland desktop. Its long-term goal is an independent distribution with its own package infrastructure while keeping the system understandable, modular, and user-controlled.

> **Development status:** early development. The live ISO uses Archinstall for disk partitioning and base installation, then automatically installs the OpenComp desktop and system layer into the target before the first reboot. The image has not yet completed full virtual-machine and real-hardware validation. Do not use this project as your primary operating system.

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

**Creating the USB with Rufus:** when Rufus asks how to write the image, choose **DD Image mode** (not ISO Image mode). Archiso live media must remain a raw hybrid image so its initramfs can find the ISO9660 volume. If the USB still appears late during startup, the current build also adds a 10-second device-discovery delay to the BIOS and UEFI live boot entries.

The installer launches Archinstall's guided text interface for disk partitioning, bootloader, user account, and the base system. Choose a minimal/base profile; OpenComp installs KDE Plasma itself. The installer does not select or erase a disk automatically. Choosing an erase-entire-disk layout deletes data on that disk. The first version does not provide a tested one-click Windows dual-boot flow.

When Archinstall finishes, the OpenComp installer automatically applies the complete OpenComp system layer to the target installation before you reboot. It installs KDE Plasma, the OpenComp Ember desktop integration, OCM, OpenComp Updater, and the original OpenComp application suite, Firefox, Konsole, Ark with ZIP/7z/RAR support, VLC, LibreOffice, Discover/Flatpak, and common system/developer utilities:

- **Updater** installs and maintains Plasma, removes obsolete Niri/Waybar components from older installations after backing up their configuration, updates Arch packages, and refreshes OpenComp apps and tools.
- **Home** is the Ember workspace dashboard with quick access to system tools and apps.
- **Settings** controls the GTK dark/light preference and opens device, driver, and module tools.
- **Store** searches configured Arch repositories and starts an explicitly authorized package transaction.
- **Monitor** refreshes CPU, memory, storage, and uptime readings.
- **Notes** edits local Markdown notes in `Documents/OpenComp Notes`.
- **App Hub** routes supported Windows, Android, and Linux installer files to their available runtimes. macOS support is an experimental information-only path, not a working general-purpose app runner.

The desktop uses KDE Plasma on Wayland with graphite surfaces and Ember-orange accents. Plasma provides the panel, application launcher, window management, system settings, notifications, and desktop effects. OpenComp apps appear in the application launcher.

A curated set of upstream apps is also included: Firefox, Dolphin, Kate, Loupe, MPV, Okular, Ark, Calculator, audio controls, and Bluetooth management. GTK and Qt applications receive coordinated dark styling, Papirus icons, and the OpenComp Ember accent. See [docs/INSTALLING.md](docs/INSTALLING.md).
