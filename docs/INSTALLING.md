# Installing OpenComp Arch

OpenComp is an installable Arch-based system with a KDE Plasma Wayland desktop. The initial installer is the official Archinstall guided installer, launched from an OpenComp-branded preflight screen.

## Before you begin

- Back up files from the laptop.
- Connect the charger.
- Prepare a USB drive for the ISO.
- Make sure the computer has a working internet connection. The installer downloads packages.
- Read the disk list carefully. The installer never preselects a disk.

**Selecting an erase-entire-disk layout in the guided installer deletes the data on that disk.** If Windows or personal files are still on the selected drive, do not choose the erase option. The first OpenComp installer does not offer a one-click, tested Windows dual-boot flow. Use manual partitioning only if you understand the existing EFI and Windows partitions and have a backup.

## Start the installer

1. Boot the OpenComp USB in UEFI mode.
2. Connect to Wi-Fi or Ethernet from the Plasma system tray or with `nmtui`.
3. Open **Welcome to OpenComp** and choose **Install OpenComp**, or launch **OpenComp Installer** from the Plasma application launcher.
4. Review the hardware report and detected disks.
5. The guided Archinstall interface opens in a terminal. Complete its keyboard, mirror, disk, bootloader, user, and profile steps.
6. Choose a minimal/base profile rather than installing a second desktop environment. Choose **SDDM** if prompted. KDE Plasma is installed by the OpenComp setup script after the base system boots.
7. Choose a Linux kernel and make a user account with administrator privileges.
8. Review the final installation summary before confirming disk changes.

Archinstall is a text-based guided installer, not a graphical partition editor. Establish the network connection before starting installation.

## Apply the OpenComp desktop layer

After the base Arch install boots, connect to the internet and run:

~~~bash
git clone https://github.com/VanillaAreux/OpenComp-Arch.git
cd OpenComp-Arch
sudo ./scripts/install-system.sh
~~~

This installs KDE Plasma, the OpenComp Ember desktop integration, OCM, common laptop services, and a curated app suite including Dolphin, Firefox, Kate, image and video viewers, Okular, Ark, calculator, system monitor, audio controls, and Bluetooth manager. It also applies the coordinated dark GTK/Qt theme and Papirus icon set. Reboot to enter **Plasma (Wayland)**.

## Upgrade an older OpenComp installation

Run the OpenComp Updater from the application launcher and approve the desktop migration. It backs up old Niri and Waybar configuration, removes those desktop packages, installs KDE Plasma, and configures SDDM for the Plasma Wayland session. Personal documents are not removed. Reboot after the migration.

## After installation

- Use the Plasma application launcher to open apps.
- Open **System Settings** to customize the desktop, display, input, and power behavior.
- Open **OpenComp Driver Assistant** to review hardware and driver recommendations.
- Open **OpenComp Module Manager** to inspect and apply .ocm bundles.
- Keep the system updated with `sudo pacman -Syu`.

## Installer and hardware caveats

The installer is the upstream Archinstall guided TUI, not a graphical partition editor. Test the ISO in a UEFI virtual machine first. The MSI GF63 11SC is an intended laptop target, but suspend, battery, fan, HDMI, webcam, Wi-Fi, Bluetooth, audio, and NVIDIA hybrid graphics still need physical-device testing.
