# OpenComp architecture

## Current phase

OpenComp is currently an Arch-based distribution project. The first deliverable is a branded Archiso live environment, not an independent package ecosystem. Using Arch Linux as the foundation lets the project work on its desktop, defaults, and tooling before it takes responsibility for package infrastructure.

The initial target is x86_64 PCs with Intel or AMD processors. KDE Plasma is the desktop, with Wayland as the preferred session. The upstream Linux kernel is used for now.

## Components

### OpenComp Core

The operating-system foundation: boot configuration, kernel choice, system services, base utilities, system defaults, update policy, and eventually the installer and release infrastructure.

### OpenComp Module Manager (OCM)

OCM manages user-level customization bundles. A module can describe supported desktop preferences such as colors, icons, wallpaper, panels, shortcuts, Dolphin settings, and application defaults.

OCM is deliberately separate from software installation. Modules are declarative data, not executable installers. The default scope is one user account. Applying a module must create a backup, record the changes, detect conflicts, and support rollback.

### OCPKG

OCPKG is the planned software package manager. It is a separate, long-term project. It will install, update, and remove software. The current Arch development image still uses pacman and Arch repositories; no independent OCPKG implementation exists yet.

### Module Library

The future Module Library will let people browse, inspect, share, and install OCM bundles. Published modules should be versioned and signed. The library must show requested permissions and compatibility before an apply action.

## Boundaries

- OCM modules are not Linux kernel loadable modules (.ko).
- OCM modules are not software packages.
- The initial live ISO is not an installer and must not be described as a production OS release.
- Third-party packages keep their upstream licenses and maintainers.
- No kernel fork is planned for the first milestones.

## Initial ISO design

The build script copies the installed Archiso releng profile into a temporary directory, overlays the OpenComp profile values, and adds the OpenComp desktop packages. This reuses the official boot entries and support files while keeping project-owned choices in this repository.

See BUILDING.md for the exact build workflow.
