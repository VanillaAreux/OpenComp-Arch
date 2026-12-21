# Installing OpenComp Arch

OpenComp boots to a live KDE Plasma desktop with a graphical OpenComp Installer. You do not run Archinstall or manually install a desktop after boot.

## Before installing

- Back up important files and connect the computer to power.
- Connect to Wi-Fi or Ethernet from the Plasma network indicator.
- Boot the USB in UEFI mode. This development release requires Secure Boot to be disabled.
- For Windows dual boot, use Windows Disk Management first to shrink the Windows volume. Leave at least 40 GiB as unallocated space; do not create or format a new volume in that space.
- If Windows uses BitLocker, save the recovery key and suspend BitLocker protection before changing boot configuration.

## Graphical installation

1. Open **Install OpenComp** from the desktop.
2. Choose **Install alongside Windows / existing OS** or **Erase the entire selected drive**.
3. Select the destination drive.
4. Enter your username, computer name, password, and timezone.
5. Review the summary and confirm.
6. Wait while OpenComp creates its Linux partition, installs the base system, KDE Plasma, the OpenComp desktop, applications, and bootloader.
7. Remove the USB and reboot.

## Dual boot safety

The alongside option requires an existing UEFI EFI System Partition and at least 40 GiB of unallocated space on the selected drive. The installer creates a new OpenComp partition only inside that free space and mounts the existing EFI partition without formatting it. It does not shrink NTFS/Windows partitions. GRUB OS detection is enabled to add Windows when it can be detected.

If no suitable unallocated space or EFI System Partition is found, the installer stops without formatting existing partitions. Shrink the Windows partition from Windows Disk Management and retry. Never select the erase option for a drive containing data you want to keep.

The erase option repartitions the entire selected drive and permanently deletes its contents. It is a separate choice with a second confirmation.

## Limitations of this development installer

This is an early UEFI-only installer. It supports a single selected destination drive, reuses an existing EFI partition for dual boot, and requires network access to download packages. It does not automatically resize Windows partitions, handle RAID/LVM layouts, or guarantee Windows detection on every firmware or BitLocker configuration. Test in a virtual machine and keep backups before using real hardware.
