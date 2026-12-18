# OpenComp Module format (OCM)

**Status:** format version 1 draft with a working Rust archive validator and limited KDE appearance apply adapter.

An OCM module is a user-friendly, declarative customization bundle. It can describe approved KDE Plasma settings and assets. It is not a software package, shell script, Linux kernel module, or privileged installer.

## Bundle layout

The distributable format is a ZIP archive with the .ocm extension:

~~~text
minimal-desktop.ocm
├── module.toml
├── preview.png            (optional, maximum 4 MiB)
└── settings/
    ├── appearance.toml
    ├── panels.toml
    ├── shortcuts.toml
    └── applications.toml
~~~

The importer currently accepts a maximum of 64 entries and 16 MiB expanded size. It rejects duplicate paths, absolute paths, traversal, backslashes, symlinks, executable entries, directory entries, and unknown file types. It extracts only into a temporary directory.

## Manifest

~~~toml
[module]
format = 1
id = "community.minimal-desktop"
name = "Minimal Desktop"
version = "1.0.0"
description = "A clean Plasma configuration."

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
~~~

## Current appearance schema

~~~toml
[appearance]
color_scheme = "OpenComp-Ember"
icon_theme = "breeze-dark"
~~~

Only the two documented keys are accepted by the first apply adapter. Values are limited to 96 ASCII characters drawn from letters, digits, spaces, hyphens, underscores, and periods. No key name, file path, or command can be chosen by a module. The adapter calls KDE configuration tools directly with fixed groups and keys.

Other sections (panels, shortcuts, and applications) can be described and structurally validated, but applying them is intentionally rejected until their value schemas and adapters are implemented.

## Transaction and rollback model

- OCM uses the current user's ~/.config/kdeglobals; it does not write system configuration.
- A complete before/after transaction journal is saved under ~/.local/share/ocm/transactions/ before the first setting is changed.
- If a write fails, OCM attempts to reverse changes already made.
- Rollback restores a prior value only when the current value still equals the value OCM applied.
- If the user or another application changed a setting after OCM applied it, OCM leaves it alone and reports a conflict.
- Transactions can be reviewed with ocm history and reverted with ocm rollback TRANSACTION_ID.

## Commands

~~~bash
ocm validate theme.ocm
ocm inspect theme.ocm
ocm pack ./theme-folder theme.ocm
ocm apply theme.ocm
ocm history
ocm rollback TRANSACTION_ID
~~~

## Safety requirements

- Modules are declarative. No shell, Python, JavaScript, or other arbitrary executable payloads.
- Settings are applied only through an allowlisted schema with validated types and values.
- Modules are user-scoped by default. System-wide changes are out of scope for format version 1.
- Applying a module never silently installs packages or downloads executable content.
- Future sharing must support publisher identity, signatures, compatibility metadata, and revocation.
