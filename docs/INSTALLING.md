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
5. The guided Archinstall interface opens in Konsole. Complete the keyboard, mirror, disk, bootloader, user, and profile steps. Choose a minimal/base profile rather than installing a second desktop environment; OpenComp installs KDE Plasma itself. Create your normal user account and grant it administrator (wheel) access. Review the final installation summary carefully before confirming disk changes.

Archinstall is a text-based guided installer, not a graphical partition editor. Establish the network connection before starting installation.

## Automatic OpenComp setup

When Archinstall exits successfully, the OpenComp installer finds the newly installed system mounted at `/mnt`, copies the OpenComp setup payload into it, and runs the OpenComp system installer inside the target. This installs KDE Plasma on Wayland, the Ember desktop defaults and wallpaper, OpenComp identity, OCM, OpenComp apps, NetworkManager, Bluetooth and laptop services, and the curated application suite.

Keep the computer connected to the internet and power during this stage. Wait for the **OpenComp has been installed successfully** message before removing the USB and rebooting. You do not need to clone the repository or manually run a setup command.

If the setup reports an error, the payload remains at `/opt/opencomp-setup` on the installed system. From a root shell in that system, retry with:

~~~bash
sudo /opt/opencomp-setup/scripts/install-system.sh
~~~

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
