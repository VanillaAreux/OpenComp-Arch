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

This checks shell syntax, package list formatting, installer and branding files, Rust formatting, unit tests, and an OCM archive round trip. It does not build or boot an ISO.

## Build the live ISO

~~~bash
sudo ./scripts/build-iso.sh
~~~

The script builds the OCM Rust engine in release mode, copies the installed official Archiso releng profile to a temporary directory, overlays OpenComp Plasma defaults and branding, merges the project package additions (including archinstall and KDE Plasma), installs OCM and the desktop launchers, and invokes mkarchiso.

The resulting ISO is written to out/. The working directory is .build/work/.

## Automated ISO build

The GitHub Actions workflow .github/workflows/iso-build.yml can be started manually or by pushes to main. It builds inside an Arch Linux container and uploads the ISO and checksum file as a short-lived artifact. A CI build is not the same as a successful virtual-machine or hardware boot test.

## Test before sharing

1. Boot the ISO in a UEFI virtual machine.
2. Confirm the KDE Plasma Wayland desktop, panel, welcome screen, hardware report, and installer launcher appear.
3. Confirm the installer opens Archinstall and shows the expected disk list.
4. Stop before confirming destructive disk changes in the VM; verify the install workflow only on a disposable virtual disk.
5. Verify the installed system reaches Plasma after its first reboot.
6. Run the OpenComp desktop setup script from the cloned repository.
7. Check networking, audio, display scaling, keyboard layout, and shutdown/reboot.
8. Test OCM module packing, applying, and rollback.
9. Test on Intel and AMD hardware where available.

The OpenComp installer is the upstream Archinstall guided TUI. A separate graphical partitioning installer is a future milestone.
