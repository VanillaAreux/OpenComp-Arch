# Building OpenComp Arch

## Host requirements

Build from an up-to-date Arch Linux installation. A virtual machine is recommended while the profile is experimental. A reasonable starting VM allocation is 4 vCPUs, 8 GB RAM, and 80 GB of virtual disk space. Leave additional free space for downloaded packages, the Archiso work directory, and the final ISO.

The build requires the official Archiso package and its releng profile at:

/usr/share/archiso/configs/releng

The build script also supports a custom profile location through ARCHISO_RELENG_PROFILE.

## Prepare the host

~~~bash
sudo pacman -Syu --needed archiso git
git clone https://github.com/VanillaAreux/OpenComp-Arch.git
cd OpenComp-Arch
~~~

## Check the project files

~~~bash
./scripts/check-profile.sh
~~~

This checks shell syntax, package list formatting, required profile files, and the OCM Rust test suite when Cargo is installed. It does not download packages or build an ISO.

## Build the live ISO

~~~bash
./scripts/build-iso.sh
~~~

The script requests root privileges when needed, copies the installed official releng profile to a temporary directory, overlays the OpenComp profile, merges the OpenComp package additions, and invokes mkarchiso.

The resulting ISO is written to out/. The working directory is .build/work/.

To use a different work or output location:

~~~bash
WORK_DIR=/path/to/work OUT_DIR=/path/to/output ./scripts/build-iso.sh
~~~

To use a different installed Archiso releng profile:

~~~bash
ARCHISO_RELENG_PROFILE=/path/to/releng ./scripts/build-iso.sh
~~~

## Test before sharing

1. Boot the ISO in a UEFI virtual machine.
2. Confirm the system reaches the Plasma desktop.
3. Check networking, audio, display scaling, keyboard layout, and shutdown/reboot.
4. Test on both Intel and AMD hardware where available.
5. Record the Archiso version, build date, checksum, and test environment for every published image.

The first milestone is a live desktop only. It does not yet partition disks or install OpenComp to a computer. Do not use it as a daily-driver operating system.
