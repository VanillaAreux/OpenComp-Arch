#!/usr/bin/env bash
# Archiso profile definition for OpenComp Arch.
# Keep this file compatible with the profiledef.sh format used by archiso.

iso_name="opencomp"
iso_label="OPENCOMP_$(date --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%Y%m)"
iso_publisher="OpenComp Project <https://github.com/VanillaAreux/OpenComp-Arch>"
iso_application="OpenComp Arch Live Environment"
iso_version="$(date --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%Y.%m.%d)"
install_dir="opencomp"

# x86_64 PC boot modes. UEFI is the primary development target.
bootmodes=('bios.syslinux'
           'uefi.systemd-boot')

# The live root filesystem is compressed as a SquashFS image.
airootfs_image_type="squashfs"
airootfs_image_tool_options=('-comp' 'xz' '-Xbcj' 'x86' '-b' '1M' '-Xdict-size' '1M')

file_permissions=(
  ["/etc/shadow"]="0:0:400"
  ["/root"]="0:0:750"
)
