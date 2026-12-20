# OpenComp hardware requirements

OpenComp targets 64-bit Intel and AMD x86_64 desktops and laptops. It uses the Niri scrollable-tiling Wayland compositor.

## Minimum requirements

| Component | Minimum |
| --- | --- |
| CPU | 64-bit dual-core Intel Core i3-class or AMD equivalent |
| Memory | 4 GB RAM |
| Storage | 40 GB free space |
| Firmware | UEFI x86_64 preferred |
| Graphics | GPU supported by an available Linux driver and Wayland |
| Display | 1280 × 720 |
| Network | Internet connection for installation and updates |

Four gigabytes is the floor, not the comfortable target. Niri is lightweight, but browsers and desktop applications still use memory. OpenComp configures zram to reduce memory pressure. Eight gigabytes or more is recommended.

## Recommended requirements

- Intel Core i5 / AMD Ryzen 5 class CPU or better.
- 8 GB RAM or more.
- 64 GB or larger SSD.
- 1920 × 1080 display.
- Wi-Fi or Ethernet with Linux-supported firmware and drivers.

A dedicated GPU is not required for the desktop. OpenComp also includes support components for common USB peripherals, printers, scanners, laptop sensors, and firmware update discovery where supported by the device vendor.

## Hardware detection and drivers

OpenComp includes **Driver Assistant** and **OpenComp Updater** in the application launcher. The updater refreshes Arch packages and OpenComp components, backs up personal settings, and places refreshed Niri/Waybar defaults beside existing files instead of overwriting them. It reads PCI and USB hardware information, shows detected graphics and network adapters, and proposes conservative firmware and graphics packages.

- Intel graphics: Mesa, Vulkan Intel, and Intel media acceleration.
- AMD graphics: Mesa, Vulkan Radeon, and Mesa video acceleration.
- NVIDIA Turing-generation and newer (including GeForce GTX 1650): `nvidia-open`, `nvidia-utils`, and PRIME utilities are included in the live image. The GTX 16-series is supported by the open kernel-module driver.
- Older NVIDIA GPUs: Nouveau remains the safer generic fallback in the live environment; Driver Assistant does not install a guessed legacy proprietary driver.
- Wi-Fi and Ethernet: standard Linux firmware and NetworkManager, with chipset-specific notes where recognizable.

The assistant asks before installing packages and does not remove existing drivers or change boot settings. It intentionally avoids guessing at older NVIDIA, Broadcom, or unknown vendor-specific drivers. A network connection is required to download packages.

Driver detection is a starting point, not a guarantee that every device works. Review the detected hardware report and verify support for your exact chipset before installing optional or legacy drivers.

## Hardware support status

OpenComp is in early development. The project does not yet claim comprehensive suspend/resume, battery-life, fan-control, HDMI, webcam, Wi-Fi, Bluetooth, audio, hybrid-graphics, or peripheral certification across all computers. NVIDIA driver inclusion improves support for Turing-and-newer cards but does not guarantee that every firmware, laptop mux, external display, or hybrid-graphics setup works. Test the live environment before installing and report hardware issues with the output of `lspci -nnk` and `lsusb`.

See [INSTALLING.md](INSTALLING.md) before installing. The installer does not choose or erase a disk automatically.
