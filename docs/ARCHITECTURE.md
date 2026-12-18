# OpenComp architecture

## Current phase

OpenComp is currently an Arch-based distribution project. The first deliverable is a branded Archiso live environment, not an independent package ecosystem. Using Arch Linux as the foundation lets the project work on its desktop, defaults, and tooling before it takes responsibility for package infrastructure.

The initial target is x86_64 PCs with Intel or AMD processors. KDE Plasma is the desktop, with Wayland as the preferred session. The upstream Linux kernel is used for now.

## Visual identity

The first edition uses a graphite-and-ember palette: deep graphite surfaces, warm orange highlights, light foreground text, and an open-ring modular mark. The live profile installs the OpenComp icon, OpenComp Ember KDE colors, and a branded wallpaper. The same wordmark and palette are used in repository documentation and desktop launchers.

## Components

### OpenComp Core

The operating-system foundation: boot configuration, kernel choice, system services, base utilities, system defaults, update policy, and eventually the installer and release infrastructure.

### OpenComp Module Manager (OCM)

OCM manages user-level customization bundles. Modules are declarative data, not executable installers. The first implementation validates and packages ZIP-compatible .ocm archives and can apply a restricted allowlist of KDE appearance settings. It records before/after values and supports conflict-aware rollback.

The initial UI uses KDE's KDialog dialogs and is available from the desktop application launcher. OCM is deliberately separate from software installation.

### OCPKG

OCPKG is the planned software package manager. It is a separate, long-term project. The current Arch development image still uses pacman and Arch repositories; no independent OCPKG implementation exists yet.

### Welcome experience

The live desktop includes a first-run welcome launcher with routes to OCM, project documentation, and an explanation of the experimental edition. It records dismissal in the user's configuration directory.

### Module Library

The future Module Library will let people browse, inspect, share, and install OCM bundles. Published modules should be versioned and signed. The library must show requested permissions and compatibility before an apply action.

## Boundaries

- OCM modules are not Linux kernel loadable modules (.ko).
- OCM modules are not software packages.
- The initial live ISO is not an installer and must not be described as a production OS release.
- Third-party packages keep their upstream licenses and maintainers.
- No kernel fork or independent package manager is planned for the first milestones.

## Initial ISO design

The build script copies the installed Archiso releng profile into a temporary directory, overlays the OpenComp desktop defaults and identity assets, merges the project package additions, builds the OCM engine, and installs the desktop launchers. This reuses the official boot entries and support files while keeping project-owned choices in this repository.

See BUILDING.md for the exact build workflow.
