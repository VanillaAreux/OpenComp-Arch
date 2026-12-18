# OpenComp Module format (OCM)

**Status:** draft, format version 1.

An OCM module is a user-friendly, declarative customization bundle. It can describe approved KDE Plasma settings and assets. It is not a software package, shell script, Linux kernel module, or privileged installer.

## Bundle layout

The intended distributable format is a ZIP archive with the .ocm extension. Its extracted layout is:

~~~text
minimal-desktop.ocm/
├── module.toml
├── preview.png
└── settings/
    ├── appearance.toml
    ├── panels.toml
    ├── shortcuts.toml
    └── applications.toml
~~~

The current CLI accepts an extracted module directory. ZIP archive reading and applying settings are not implemented yet.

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
shortcuts = "settings/shortcuts.toml"
~~~

## Required safety model

- Modules apply to the current user by default.
- Normal modules cannot execute code or shell commands.
- Normal modules cannot access the network or write system files.
- Every setting key and value must be checked against a versioned schema before application.
- Paths must remain inside the module bundle.
- A backup must be created before applying changes.
- Every change must be recorded with its previous and new value.
- Failure during application must trigger rollback.
- Uninstall must not blindly overwrite a manual edit made after application.
- Conflicts with already-applied modules must be shown before changes are made.
- Any future system-wide or software-install request must use a separate, explicit permission flow. It is not part of format version 1.

## Manifest rules in version 1

- module.format must equal 1.
- module.id uses lowercase dot-separated segments containing letters, numbers, and hyphens.
- module.version and compatibility.minimum_opencomp use semantic version syntax.
- compatibility.desktop must be plasma.
- permissions.scope must be user. All three permission booleans must be false.
- backup.required and backup.automatic_rollback must both be true.
- Settings entries are limited to appearance, panels, shortcuts, and applications.
- Each settings path must be a relative TOML file below settings/.
- Files must exist inside the module directory and parse as TOML.

The initial Rust tool validates this structural contract. It does not yet apply settings or prove that every setting value is semantically supported by a particular Plasma release. The apply engine must add strict per-key schemas before it is implemented.
