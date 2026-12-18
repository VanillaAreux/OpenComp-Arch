# OpenComp hardware requirements

OpenComp targets 64-bit Intel and AMD x86_64 computers. It uses KDE Plasma on Wayland, with an Arch Linux base.

## Minimum requirements

| Component | Minimum |
| --- | --- |
| CPU | 64-bit dual-core Intel Core i3-class or AMD equivalent |
| Memory | 4 GB RAM |
| Storage | 40 GB free space |
| Firmware | UEFI x86_64 preferred |
| Graphics | Intel, AMD, or NVIDIA GPU with a working Linux driver |
| Display | 1280 × 720 |
| Network | Internet connection for installation and updates |

Four gigabytes is the floor, not the comfortable target. KDE can run at 4 GB, but browser tabs and larger applications compete for memory. OpenComp installs zram support to reduce memory pressure. Eight gigabytes or more is recommended.

## Recommended requirements

- Intel Core i5 / AMD Ryzen 5 class CPU or better.
- 8 GB RAM or more.
- 64 GB or larger SSD.
- 1920 × 1080 display.
- Wi-Fi 5 or newer or Ethernet.

A dedicated GPU is not required for the desktop.

## MSI GF63 Thin 11SC target

The MSI GF63 Thin 11SC-693 specification lists an Intel Core i5-11400H, NVIDIA GeForce GTX 1650 Max-Q with 4 GB video memory, 8 GB DDR4 memory, a 256 GB NVMe SSD, and Intel Wi-Fi 6 AX201. Other 11SC regional configurations can vary, so the live hardware report checks the actual machine before installation.

OpenComp's laptop setup script:
- Installs Intel microcode and the standard Linux firmware package.
- Installs NetworkManager and Bluetooth support.
- Enables power-profiles-daemon and thermald.
- Enables zram using half of system RAM.
- Detects GTX 1650 / TU117 hardware and installs the current Arch `nvidia-open` and PRIME packages.

Arch Linux moved its main NVIDIA driver packages to open kernel modules in the 590 driver series. Its announcement specifically includes Turing GPUs and the GTX 1650 family. Do not select this driver for older Pascal, Maxwell, or Kepler GPUs.

## Hardware support status

The GF63 11SC is the initial target, not a certified device yet. The repository does not claim successful suspend/resume, battery-life, fan-control, HDMI, webcam, Wi-Fi, Bluetooth, audio, or hybrid-graphics testing until those tests have been performed on the physical laptop.

## References

- [MSI GF63 Thin 11SC-693 specification sheet](https://storage-asset.msi.com/specSheet/us/nb/GF63%20Thin%2011SC-693.pdf)
- [Arch Linux NVIDIA 590 driver transition notice](https://archlinux.org/news/nvidia-590-driver-drops-pascal-support-main-packages-switch-to-open-kernel-modules/)
- [Arch Linux archinstall package](https://archlinux.org/packages/extra/any/archinstall/)

See [INSTALLING.md](INSTALLING.md) before installing. The installer does not choose or erase a disk automatically.
