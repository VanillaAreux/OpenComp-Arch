# OpenComp Linux

**Open. Modular. Yours.**

OpenComp is an x86_64 Linux distribution project, beginning with an Arch-based development edition. The first milestone is a reproducible live ISO with KDE Plasma on Wayland. The long-term goal is to build an independent distribution with its own package infrastructure while keeping the system understandable, modular, and user-controlled.

> **Development status:** early development. The repository does not yet produce a tested release ISO. Do not use this project as your primary operating system.

## Project goals

- A clean, lightweight KDE Plasma desktop with Wayland as the preferred session.
- A reproducible Archiso-based development image for Intel and AMD x86_64 PCs.
- Safe, reversible desktop customization through **OpenComp Module Manager (OCM)**.
- A future independent software package manager, **OCPKG**.
- Clear separation between the OS foundation, software installation, and user customization.

## Architecture

| Project | Responsibility |
| --- | --- |
| OpenComp Core | Base operating system, boot, services, updates, and system defaults |
| OCM | Declarative, user-scoped desktop customization bundles (.ocm) |
| OCPKG | Future package manager for actual software |
| Module Library | Distribution and discovery of signed OCM bundles |

OCM modules are not Linux kernel modules and are not software packages. They describe approved settings, assets, and preferences. They must not execute arbitrary scripts or silently make system-wide changes.

## Build the development ISO

Build on an Arch Linux machine or VM. The build host needs the archiso package and enough free disk space for the working tree and ISO output.

~~~bash
sudo pacman -Syu --needed archiso git
git clone https://github.com/VanillaAreux/OpenComp-Arch.git
cd OpenComp-Arch
./scripts/check-profile.sh
sudo ./scripts/build-iso.sh
~~~

The ISO is written to out/. See docs/BUILDING.md for details. The build uses the installed official Archiso releng profile as its bootable base and overlays OpenComp's tracked profile settings.

## Repository map

~~~text
docs/                    Architecture, roadmap, and module format
modules/examples/        Example declarative OCM module
profiles/opencomp-arch/  Archiso profile customizations
scripts/                 ISO build and profile checks
tools/ocm-cli/           Early Rust OCM validator
~~~

## Development principles

1. Prefer upstream Linux and KDE components until OpenComp has a concrete reason to replace them.
2. Keep the first ISO small enough to build and test frequently.
3. Make destructive or system-wide operations explicit.
4. Back up user settings before applying modules and support reliable rollback.
5. Do not claim an image is installable or release-ready until it has been tested on real hardware and in a virtual machine.

## License

Original OpenComp code is licensed under **GNU GPL version 3 or (at your option) any later version**. See LICENSE. Third-party components retain their own licenses; this license does not relicense Arch Linux, Linux, KDE, or bundled upstream software.
