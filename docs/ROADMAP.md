# OpenComp roadmap

This roadmap describes intended milestones. A milestone is not complete merely because its files exist; it needs testing and a recorded result.

## Foundation

### 0.1 - First live image (in progress)
- [x] Create the project repository and initial architecture.
- [x] Add an Archiso profile overlay and build script.
- [x] Define the initial KDE Plasma package selection.
- [x] Add the OCM format draft and validator scaffold.
- [ ] Build the ISO on an Arch Linux host.
- [ ] Boot-test in a UEFI virtual machine.
- [ ] Verify the live desktop on Intel and AMD hardware.

### 0.2 - Usable development edition
- Establish OpenComp branding and desktop defaults.
- Add a first-run welcome screen and system information page.
- Document supported hardware and known limitations.
- Establish reproducible build metadata and signed checksums.

### 0.3 - Installation
- Decide on an installer and supported partitioning flows.
- Implement safe installation, bootloader setup, user creation, and recovery.
- Test upgrades and fresh installs before calling the image installable.

### 0.4 - Distribution infrastructure
- Define update channels and snapshot policy.
- Establish package provenance, signing, mirrors, and build automation.
- Keep the Arch compatibility layer explicit while the long-term package strategy is evaluated.

## OpenComp Module Manager (OCM)

### 0.1 - Manifest validator (in progress)
- [x] Define a versioned module manifest.
- [x] Enforce user-only scope and safe permission defaults.
- [x] Validate module metadata and settings file paths.
- [x] Add CLI tests.
- [ ] Validate the example module on a real build host.

### 0.2 - KDE configuration importer
- Import selected supported KDE settings into a module.
- Avoid copying secrets, account tokens, recent-file lists, and machine-specific state.

### 0.3 - Backups and restoration
- Capture the previous value of every setting before applying.
- Keep a transaction log and provide rollback.
- Detect manual user edits before restoring or uninstalling.

### 0.4 - Graphical module creator
- Build a settings-driven GUI with preview and clear permission review.
- Create modules without requiring users to edit TOML.

### 0.5 - Apply, disable, and update
- Implement schema-validated settings adapters for supported Plasma versions.
- Add conflict detection and safe rollback.
- Support the .ocm archive format.

### 0.6 - Sharing and trust
- Add module signatures, publisher identity, compatibility metadata, and review controls.
- Build the Module Library.

## OCPKG

OCPKG is intentionally not part of the first ISO milestone. First document requirements for package metadata, signatures, dependency resolution, rollback, repository snapshots, and compatibility. Do not replace pacman until a separate package manager can safely maintain a complete system.
