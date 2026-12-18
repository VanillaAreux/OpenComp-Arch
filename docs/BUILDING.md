# Building OpenComp Arch

## Host requirements

Build from an up-to-date Arch Linux installation. A virtual machine is recommended while the profile is experimental. A reasonable starting VM allocation is 4 vCPUs, 8 GB RAM, and 80 GB of virtual disk space. Leave additional free space for package downloads, the Archiso working directory, and the final ISO.

The build requires the official Archiso package, Rust/Cargo, and the releng profile at /usr/share/archiso/configs/releng. The build script also supports a custom profile location through ARCHISO_RELENG_PROFILE.

## Prepare the host

~~~bash
sudo pacman -Syu --needed archiso git rust
git clone https://github.com/VanillaAreux/OpenComp-Arch.git
cd OpenComp-Arch
~~~

## Check the project files

~~~bash
./scripts/check-profile.sh
~~~

This checks shell syntax, package list formatting, required branding and profile files, Rust formatting, unit tests, and an OCM archive round trip. It does not build or boot an ISO.

## Build the live ISO

~~~bash
sudo ./scripts/build-iso.sh
~~~

The script builds the OCM Rust engine in release mode, copies the installed official Archiso releng profile to a temporary directory, overlays OpenComp defaults and branding, merges the OpenComp package additions, installs the OCM engine and KDE launcher scripts, and invokes mkarchiso.

The resulting ISO is written to out/. The working directory is .build/work/.

## Automated ISO build

The GitHub Actions workflow .github/workflows/iso-build.yml can be started manually from the repository's Actions tab. It builds inside an Arch Linux container and uploads the ISO and checksum file as an artifact. This workflow has not been run by this change and its output still needs a real VM boot test.

## Test before sharing

1. Boot the ISO in a UEFI virtual machine.
2. Confirm the system reaches the Plasma desktop and the welcome dialog appears.
3. Check networking, audio, display scaling, keyboard layout, and shutdown/reboot.
4. Open OCM, pack and inspect the example module, apply it, and test rollback.
5. Change a theme setting manually after applying a module; confirm rollback reports the conflict and preserves the manual edit.
6. Test on Intel and AMD hardware where available.
7. Record Archiso version, build date, checksum, and test environment for every published image.

The first milestone is a live desktop only. It does not yet partition disks or install OpenComp to a computer. Do not use it as a daily-driver operating system.
