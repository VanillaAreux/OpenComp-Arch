# OpenComp Module Manager (OCM)

OCM is a user-scoped desktop customization manager. Modules are declarative preferences, not software packages, kernel modules, shell scripts, or privileged installers.

## Commands

~~~bash
ocm validate path/to/module.ocm
ocm inspect path/to/module.ocm
ocm pack path/to/extracted-module output.ocm
ocm apply path/to/module.ocm
ocm history
ocm rollback TRANSACTION_ID
~~~

Format 1 archives are ZIP-compatible .ocm files. The importer rejects path traversal, duplicate paths, symlinks, executable entries, unexpected file types, oversized files, and unsupported manifests. It extracts only into a temporary directory.

The first apply adapter supports two KDE user settings: the color scheme and icon theme in ~/.config/kdeglobals. It invokes only KDE's kreadconfig6 and kwriteconfig6 utilities with fixed groups and keys. No shell or module-provided command is executed. A durable before/after journal is saved before the first write. Rollback restores a prior value only while the current value still equals the value OCM applied; manual edits are preserved and reported as conflicts.

Panels, shortcuts, application defaults, wallpaper application, settings import, signatures, and the Module Library remain future work. They are not silently accepted by the apply adapter. The GUI is a KDE-native KDialog front end over the same CLI.
