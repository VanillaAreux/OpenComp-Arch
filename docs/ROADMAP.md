# OpenComp roadmap

A milestone is not complete merely because its files exist; it needs a build, test, and recorded result.

## Foundation

### 0.1 - First live image (in progress)
- [x] Create the project repository and initial architecture.
- [x] Add an Archiso profile overlay and build script.
- [x] Define the initial KDE Plasma package selection.
- [x] Add CI validation for the source, profile, and Rust tools.
- [x] Add OpenComp identity assets, KDE color scheme, wallpaper, desktop icon, and launchers.
- [x] Add a first-run welcome screen.
- [x] Add an automated Arch-container ISO build workflow.
- [ ] Run the ISO build workflow and inspect its artifact.
- [ ] Boot-test in a UEFI virtual machine.
- [ ] Verify the live desktop on Intel and AMD hardware.

### 0.2 - Usable development edition
- [x] Establish the first branded desktop defaults.
- [x] Add a first-run welcome screen and system information page.
- [ ] Record supported hardware and known limitations from real tests.
- [ ] Establish reproducible build metadata and signed checksums.

### 0.3 - Installation
- [ ] Choose an installer only after the live desktop boots reliably.
- [ ] Implement safe installation, bootloader setup, user creation, and recovery.
- [ ] Test upgrades and fresh installs before calling the image installable.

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

OCPKG is intentionally not part of the first ISO milestone. First document requirements for package metadata, signatures, dependency resolution, rollback, repository snapshots, and compatibility. Do not replace pacman until a separate package manager can safely maintain a complete system.
