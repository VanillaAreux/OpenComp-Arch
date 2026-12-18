# OpenComp hardware requirements

OpenComp targets 64-bit Intel and AMD x86_64 desktops and laptops. It uses KDE Plasma on Wayland with an Arch Linux base.

## Minimum requirements

| Component | Minimum |
| --- | --- |
| CPU | 64-bit dual-core Intel Core i3-class or AMD equivalent |
| Memory | 4 GB RAM |
| Storage | 40 GB free space |
| Firmware | UEFI x86_64 preferred |
| Graphics | GPU supported by an available Linux driver |
| Display | 1280 × 720 |
| Network | Internet connection for installation and updates |

Four gigabytes is the floor, not the comfortable target. KDE can run at 4 GB, but browser tabs and larger applications compete for memory. OpenComp configures zram to reduce memory pressure. Eight gigabytes or more is recommended.

## Recommended requirements

- Intel Core i5 / AMD Ryzen 5 class CPU or better.
- 8 GB RAM or more.
- 64 GB or larger SSD.
- 1920 × 1080 display.
- Wi-Fi or Ethernet with Linux-supported firmware and drivers.

A dedicated GPU is not required for the desktop.

## Hardware detection and drivers

OpenComp includes **Driver Assistant** in the welcome screen and application launcher. It reads PCI and USB hardware information, shows detected graphics and network adapters, and proposes a conservative set of firmware and common graphics packages.

- Intel graphics: Mesa, Vulkan Intel, and Intel media acceleration.
- AMD graphics: Mesa, Vulkan Radeon, and Mesa video acceleration.
- NVIDIA Turing-generation and newer: the Arch open-kernel-module driver where detected.
- Wi-Fi and Ethernet: the standard Linux firmware bundle and NetworkManager, with chipset-specific notes where recognizable.

The assistant asks before installing packages and does not remove existing drivers or change boot settings. It intentionally avoids guessing at older NVIDIA, Broadcom, or unknown vendor-specific drivers. Those devices may need a different package or a kernel-specific setup. A network connection is required to download packages.

Driver detection is a starting point, not a guarantee that every device works. Review the detected hardware report and verify support for your exact chipset before installing optional or legacy drivers.

## Hardware support status

OpenComp is in early development. The project does not yet claim comprehensive suspend/resume, battery-life, fan-control, HDMI, webcam, Wi-Fi, Bluetooth, audio, hybrid-graphics, or peripheral certification across all computers. Please test the live environment before installing and report hardware issues with the output of `lspci -nnk` and `lsusb`.

See [INSTALLING.md](INSTALLING.md) before installing. The installer does not choose or erase a disk automatically.
