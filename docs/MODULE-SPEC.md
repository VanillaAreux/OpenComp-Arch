# OCM Module Format: Initial Specification

**Status:** design draft, format version 1.

## Purpose

An OCM module is a shareable bundle of user-level desktop and application preferences. It is closer to a safe, reversible configuration profile than to a traditional Linux software package.

Examples include:
- Plasma colors, icons, fonts, wallpaper, and supported panel layouts
- desktop widgets and shortcuts
- Dolphin preferences
- terminal and editor preferences
- supported application defaults

An OCM module does not install software, load kernel modules, or run arbitrary scripts. Software dependencies belong to the operating-system package manager.

## Proposed archive

A module uses the `.ocm` extension and is a ZIP-compatible archive:

```text
example.ocm
├── module.toml
├── preview.png
└── settings/
    ├── appearance.toml
    ├── panels.toml
    └── shortcuts.toml
```

## Manifest draft

```toml
[module]
format = 1
id = "community.minimal-desktop"
name = "Minimal Desktop"
version = "1.0.0"
description = "A clean KDE Plasma configuration."

[compatibility]
desktop = "plasma"
minimum_opencomp = "0.1.0"

[permissions]
scope = "user"
network = false
system_files = false
execute_code = false

[backup]
required = true
automatic_rollback = true

[settings]
appearance = "settings/appearance.toml"
panels = "settings/panels.toml"
shortcuts = "settings/shortcuts.toml"
```

## Safety requirements

1. Modules are declarative. No shell, Python, JavaScript, or other arbitrary executable payloads.
2. The importer validates archive paths and rejects path traversal, symlinks, unexpected files, oversized assets, and unsupported format versions.
3. Settings are applied only through an allowlisted schema with validated types and values.
4. Modules are user-scoped by default. System-wide changes are out of scope for format version 1.
5. Before applying, OCM creates a recoverable backup of every setting it will change.
6. Every change is recorded with the prior value and the applied value.
7. If application fails partway through, OCM attempts automatic rollback.
8. Uninstall restores a prior value only if the current value still matches the value OCM applied. If the user changed it afterward, OCM reports a conflict instead of overwriting that change.
9. Applying a module never silently installs packages or downloads executable content.
10. Future module sharing must support publisher identity, signatures, versioning, and revocation.

## Initial prototype scope

The first prototype should work on a normal KDE Plasma installation, independently of the OpenComp operating system:

- inspect and import a limited allowlist of settings
- create a module archive
- validate and preview a module
- back up and apply settings for the current user
- restore settings safely

The first prototype should not attempt to support every Plasma setting. Start with a small, testable set and expand the schema deliberately.
