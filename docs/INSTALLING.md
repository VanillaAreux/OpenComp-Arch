# Installing OpenComp Arch

OpenComp is moving from a live desktop to an installable Arch-based system. The initial installer is the official Archinstall guided installer, launched from an OpenComp-branded preflight screen. This keeps disk partitioning, bootloader setup, account creation, and installation in a maintained upstream installer instead of a first-party disk-writing script.

## Before you begin

- Back up files from the laptop.
- Connect the charger.
- Prepare a USB drive for the ISO.
- Make sure the computer has a working internet connection. The installer downloads packages.
- Read the disk list carefully. The installer never preselects a disk.

**Selecting an erase-entire-disk layout in the guided installer deletes the data on that disk.** If Windows or personal files are still on the selected drive, do not choose the erase option. The first OpenComp installer does not offer a one-click, tested Windows dual-boot flow. Use manual partitioning only if you understand the existing EFI and Windows partitions and have a backup.

## Start the installer

1. Boot the OpenComp USB in UEFI mode.
2. Connect to Wi-Fi or Ethernet from the KDE network icon.
3. Open **Welcome to OpenComp** and choose **Install OpenComp**, or launch **OpenComp Installer** from the application menu.
4. Review the hardware report and detected disks.
5. The guided Archinstall interface opens in a terminal. Complete its keyboard, mirror, disk, bootloader, user, and profile steps.
6. Choose the **Desktop** profile, **Plasma**, and **SDDM**. For the MSI GF63's GTX 1650 (Turing generation), choose the NVIDIA open kernel module driver option when offered. Do not apply that choice to older NVIDIA generations.
7. Choose a Linux kernel and make a user account with administrator privileges.
8. Review the final installation summary before confirming disk changes.

Archinstall is a text-based guided installer, not a Calamares graphical partition editor. Its guided steps and config format are maintained upstream. Establish the network connection before starting installation.

## Apply the OpenComp desktop layer

The base installer creates the bootable Arch + KDE system. On the first boot, connect to the internet and run:

~~~bash
git clone https://github.com/VanillaAreux/OpenComp-Arch.git
cd OpenComp-Arch
sudo ./scripts/install-system.sh
~~~

This installs the OpenComp Ember desktop identity, OCM, core desktop utilities, laptop services, zram, and (when GTX 1650 / TU117 hardware is detected) the NVIDIA open-kernel-module and PRIME packages. It also sets the installed system identity to OpenComp Arch.

Reboot when the setup script completes.

## After installation

- Open **Welcome to OpenComp**.
- Open **OpenComp Module Manager** to inspect and apply .ocm desktop bundles.
- Use `ocm history` to inspect OCM changes and `ocm rollback TRANSACTION_ID` to revert a transaction.
- Keep the system updated with `sudo pacman -Syu`.

## Installer and hardware caveats

The installer is the upstream Archinstall guided TUI. It is not a custom graphical partition editor. Test the ISO in a UEFI virtual machine first. The MSI GF63 11SC is the first intended laptop target, but suspend, battery, fan, HDMI, webcam, Wi-Fi, Bluetooth, audio, and NVIDIA hybrid graphics must still be verified on the physical device.
