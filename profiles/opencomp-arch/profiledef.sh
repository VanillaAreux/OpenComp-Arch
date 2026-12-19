#!/usr/bin/env bash
# OpenComp Arch profile overlay for the official Archiso releng profile.
# Boot files and other upstream support assets are copied from releng at build time.
BUILD_EPOCH="${SOURCE_DATE_EPOCH:-$(date +%s)}"
iso_name="opencomp-arch"
iso_label="OPENCOMP_$(date --date="@$BUILD_EPOCH" +%Y%m)"
iso_publisher="OpenComp Project"
iso_application="OpenComp Arch Installable Development Environment"
iso_version="$(date --date="@$BUILD_EPOCH" +%Y.%m.%d)"
install_dir="arch"
bootmodes=('bios.syslinux' 'uefi.systemd-boot')
pacman_conf="pacman.conf"
airootfs_image_type="squashfs"
airootfs_image_tool_options=('-comp' 'xz' '-Xbcj' 'x86,arm64' '-b' '1M' '-Xdict-size' '1M')
file_permissions=(
  ["/etc/shadow"]="0:0:400"
  ["/root"]="0:0:750"
  ["/root/.automated_script.sh"]="0:0:755"
  ["/root/.gnupg"]="0:0:700"
  ["/usr/local/bin/choose-mirror"]="0:0:755"
  ["/usr/local/bin/Installation_guide"]="0:0:755"
  ["/usr/local/bin/livecd-sound"]="0:0:755"
  ["/usr/local/bin/opencomp-welcome"]="0:0:755"
  ["/usr/local/bin/opencomp-installer"]="0:0:755"
  ["/usr/local/bin/opencomp-driver-assistant"]="0:0:755"
  ["/usr/local/bin/opencomp-hardware-report"]="0:0:755"
  ["/usr/local/bin/opencomp-ocm-manager"]="0:0:755"
  ["/usr/bin/ocm"]="0:0:755"
  ["/etc/sudoers.d/10-opencomp-live"]="0:0:440"
  ["/home/opencomp"]="1000:1000:755"
  ["/home/opencomp/.config"]="1000:1000:755"
  ["/home/opencomp/.config/niri"]="1000:1000:755"
  ["/home/opencomp/.config/niri/config.kdl"]="1000:1000:644"
  ["/home/opencomp/.config/waybar"]="1000:1000:755"
  ["/home/opencomp/.config/waybar/config.jsonc"]="1000:1000:644"
  ["/home/opencomp/.config/waybar/style.css"]="1000:1000:644"
)
