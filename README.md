<p align="center">
  <img src="assets/branding/opencomp-wordmark.svg" alt="OpenComp. Open. Modular. Yours." width="620">
</p>

# OpenComp Arch

**Open. Modular. Yours.**

OpenComp is an x86_64 Linux distribution project, beginning with an Arch-based development edition. The first milestone is a reproducible live ISO with KDE Plasma on Wayland. The long-term goal is an independent distribution with its own package infrastructure while keeping the system understandable, modular, and user-controlled.

> **Development status:** early development. The ISO build is being automated, but no release image is claimed to be boot-tested yet. Do not use this project as your primary operating system.

## Project goals

- A clean, dark KDE Plasma desktop with the OpenComp Ember orange accent and Wayland as the preferred session.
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

OCM modules are not Linux kernel modules and are not software packages. They describe approved settings and assets. They do not run arbitrary scripts, access the network, or make system-wide changes.

## OpenComp Module Manager

The repository includes an OCM Rust engine and a KDE-native KDialog manager. It can validate and inspect extracted modules or ZIP-compatible .ocm files, create archives, apply the initial KDE appearance allowlist, show transaction history, and roll back prior settings.

The first apply adapter supports only:
- KDE color scheme (kdeglobals: General/ColorScheme)
- KDE icon theme (kdeglobals: Icons/Theme)

OCM writes a before/after transaction journal before applying settings. During rollback, it restores each previous value only if the current value still matches what OCM applied. Later user edits are preserved and reported as conflicts. Panels, shortcuts, app defaults, signatures, and the Module Library remain future work.

## Build the development ISO

Build on an up-to-date Arch Linux machine or VM. The host needs Archiso, Rust/Cargo, and enough free disk space.

~~~bash
sudo pacman -Syu --needed archiso git rust
git clone https://github.com/VanillaAreux/OpenComp-Arch.git
cd OpenComp-Arch
./scripts/check-profile.sh
sudo ./scripts/build-iso.sh
~~~

The ISO is written to out/. See docs/BUILDING.md. A manually triggered GitHub Actions workflow also builds the ISO in an Arch Linux container and uploads it as a short-lived artifact. A CI build is not the same as a successful virtual-machine or hardware boot test.

## Repository map

~~~text
assets/branding/         Original OpenComp SVG identity assets
docs/                    Architecture, roadmap, and module format
modules/examples/        Example declarative OCM module
profiles/opencomp-arch/  Archiso overlay, desktop defaults, wallpaper, icon
scripts/                 ISO build, checks, OCM manager, welcome screen
tools/ocm-cli/           Rust OCM archive validator and safe apply engine
.github/workflows/       Validation and ISO build workflows
~~~

## Development principles

1. Prefer upstream Linux and KDE components until OpenComp has a concrete reason to replace them.
2. Keep the first ISO small enough to build and test frequently.
3. Make destructive or system-wide operations explicit.
4. Back up user settings before applying modules and support reliable rollback.
5. Do not claim an image is installable or release-ready until it has been tested on real hardware and in a virtual machine.
6. Keep pacman as the package manager in the Arch-based edition. OCPKG is a separate future project.

## License

Original OpenComp code is licensed under **GNU GPL version 3 or (at your option) any later version**. See LICENSE. Third-party components retain their own licenses; this license does not relicense Arch Linux, Linux, KDE, or bundled upstream software.
