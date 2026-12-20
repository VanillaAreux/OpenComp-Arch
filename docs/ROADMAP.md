# OpenComp roadmap

A milestone is not complete merely because its files exist; it needs a build, test, and recorded result.

## Foundation

### 0.1 - Installable development edition (in progress)
- [x] Create the project repository and initial architecture.
- [x] Add an Archiso profile overlay and build script.
- [x] Define the initial KDE Plasma package selection.
- [x] Add CI validation for the source, profile, and Rust tools.
- [x] Add OpenComp identity assets, KDE color scheme, wallpaper, desktop icon, and launchers.
- [x] Add a first-run welcome screen.
- [x] Add an Archinstall guided installer launcher with RAM, CPU, network, and disk preflight checks.
- [x] Add the first installed-system branding and laptop-support setup script.
- [x] Document the 4 GiB minimum and the MSI GF63 11SC target.
- [ ] Build the new ISO and inspect its artifact.
- [ ] Boot-test the installer in a UEFI virtual machine.
- [ ] Complete a full install and first reboot on the MSI GF63 11SC.
- [ ] Verify Wi-Fi, audio, webcam, suspend/resume, battery, fan control, HDMI, and NVIDIA hybrid graphics.

### 0.2 - Usable development edition
- [x] Establish the first branded desktop defaults.
- [x] Add a first-run welcome screen and system information page.
- [ ] Add visual first-run configuration for accounts, updates, and power settings.\n- [x] Give the Niri desktop a coordinated Ember panel, focused launcher, and app-specific quick keys.\n- [x] Polish the original Home, Settings, Store, Monitor, and Notes applications around a shared visual system.\n- [ ] Add integration tests for the desktop apps and test the complete first-boot experience.
- [ ] Establish reproducible build metadata and signed checksums.

### 0.3 - Installation and recovery
- [x] Use the upstream Archinstall guided flow for disk, account, and bootloader setup.
- [ ] Add a dedicated graphical installer after the first install path is proven.
- [ ] Decide and test a supported Windows dual-boot workflow.
- [ ] Add recovery media and tested restore procedures.
- [ ] Test fresh installs and upgrades before calling the image production-ready.

### 0.4 - Distribution infrastructure
- [ ] Define update channels and snapshot policy.
- [ ] Establish package provenance, signing, mirrors, and build automation.
- [ ] Keep the Arch compatibility layer explicit while the long-term package strategy is evaluated.

## OpenComp Module Manager (OCM)

### 0.1 - Manifest and archive handling
- [x] Define a versioned module manifest.
- [x] Enforce user-only scope and safe permission defaults.
- [x] Validate metadata, settings paths, and TOML files.
- [x] Support ZIP-compatible .ocm packing and safe extraction.
- [x] Test archive round trips and traversal rejection.

### 0.2 - First apply adapter
- [x] Apply allowlisted KDE color-scheme and icon-theme settings.
- [x] Store a before/after transaction journal before changes.
- [x] Attempt automatic rollback on write failure.
- [x] Preserve later manual edits and report rollback conflicts.
- [ ] Add more schema-validated settings adapters.

### 0.3 - Graphical manager
- [x] Add a KDE-native manager for inspect, pack, apply, history, and rollback.
- [ ] Add a visual module preview and settings editor.
- [ ] Add a KDE settings importer that excludes secrets and machine-specific state.

### 0.4 - Sharing and trust
- [ ] Add module signatures, publisher identity, compatibility checks, and revocation.
- [ ] Build the Module Library.

## OCPKG

OCPKG is intentionally not part of the first installable milestone. Do not replace pacman until a separate package manager can safely maintain a complete system.
