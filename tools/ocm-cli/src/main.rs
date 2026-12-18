use serde::Deserialize;
use std::{
    collections::BTreeMap,
    env, fs,
    path::{Component, Path, PathBuf},
    process,
};

#[derive(Debug, Deserialize)]
#[serde(deny_unknown_fields)]
struct Manifest {
    module: ModuleMetadata,
    compatibility: Compatibility,
    permissions: Permissions,
    backup: Backup,
    settings: BTreeMap<String, String>,
}

#[derive(Debug, Deserialize)]
#[serde(deny_unknown_fields)]
struct ModuleMetadata {
    format: u32,
    id: String,
    name: String,
    version: String,
    description: String,
}

#[derive(Debug, Deserialize)]
#[serde(deny_unknown_fields)]
struct Compatibility {
    desktop: String,
    minimum_opencomp: String,
}

#[derive(Debug, Deserialize)]
#[serde(deny_unknown_fields)]
struct Permissions {
    scope: String,
    network: bool,
    system_files: bool,
    execute_code: bool,
}

#[derive(Debug, Deserialize)]
#[serde(deny_unknown_fields)]
struct Backup {
    required: bool,
    automatic_rollback: bool,
}

fn validate_id(id: &str) -> bool {
    let segments: Vec<&str> = id.split('.').collect();
    !segments.is_empty()
        && segments.iter().all(|segment| {
            !segment.is_empty()
                && segment
                    .chars()
                    .all(|c| c.is_ascii_lowercase() || c.is_ascii_digit() || c == '-')
                && !segment.starts_with('-')
                && !segment.ends_with('-')
        })
}

fn validate_module(root: &Path) -> Result<Manifest, String> {
    let root = root
        .canonicalize()
        .map_err(|e| format!("cannot open module directory: {e}"))?;
    if !root.is_dir() {
        return Err("module path is not a directory".into());
    }

    let manifest_path = root.join("module.toml");
    let manifest_path = manifest_path
        .canonicalize()
        .map_err(|e| format!("module.toml is missing or unreadable: {e}"))?;
    if !manifest_path.starts_with(&root) || !manifest_path.is_file() {
        return Err("module.toml must be a regular file inside the module directory".into());
    }

    let source =
        fs::read_to_string(&manifest_path).map_err(|e| format!("cannot read module.toml: {e}"))?;
    let manifest: Manifest =
        toml::from_str(&source).map_err(|e| format!("invalid module.toml: {e}"))?;

    if manifest.module.format != 1 {
        return Err(format!(
            "unsupported module format {}; this tool supports format 1",
            manifest.module.format
        ));
    }
    if !validate_id(&manifest.module.id) {
        return Err("module.id must use lowercase dot-separated segments with letters, numbers, and hyphens".into());
    }
    if manifest.module.name.trim().is_empty() || manifest.module.description.trim().is_empty() {
        return Err("module.name and module.description must not be empty".into());
    }
    semver::Version::parse(&manifest.module.version)
        .map_err(|e| format!("module.version is not valid semantic version syntax: {e}"))?;
    semver::Version::parse(&manifest.compatibility.minimum_opencomp).map_err(|e| {
        format!("compatibility.minimum_opencomp is not valid semantic version syntax: {e}")
    })?;

    if manifest.compatibility.desktop != "plasma" {
        return Err("format 1 currently supports compatibility.desktop = \"plasma\" only".into());
    }
    if manifest.permissions.scope != "user"
        || manifest.permissions.network
        || manifest.permissions.system_files
        || manifest.permissions.execute_code
    {
        return Err(
            "format 1 requires user scope and forbids network, system files, and code execution"
                .into(),
        );
    }
    if !manifest.backup.required || !manifest.backup.automatic_rollback {
        return Err("format 1 requires backups and automatic rollback".into());
    }
    if manifest.settings.is_empty() {
        return Err("at least one settings file must be declared".into());
    }

    for (section, relative) in &manifest.settings {
        if !matches!(
            section.as_str(),
            "appearance" | "panels" | "shortcuts" | "applications"
        ) {
            return Err(format!("unsupported settings section: {section}"));
        }

        let relative_path = Path::new(relative);
        let first_component = relative_path.components().next();
        if relative_path.is_absolute()
            || relative_path
                .components()
                .any(|part| !matches!(part, Component::Normal(_)))
            || first_component.map(|part| part.as_os_str())
                != Some(std::ffi::OsStr::new("settings"))
            || relative_path.extension().and_then(|ext| ext.to_str()) != Some("toml")
        {
            return Err(format!(
                "settings.{section} must be a relative TOML file inside settings/"
            ));
        }

        let candidate = root.join(relative_path);
        let canonical = candidate
            .canonicalize()
            .map_err(|e| format!("settings.{section} file is missing or unreadable: {e}"))?;
        if !canonical.starts_with(&root) || !canonical.is_file() {
            return Err(format!(
                "settings.{section} resolves outside the module directory"
            ));
        }

        let settings_source = fs::read_to_string(&canonical)
            .map_err(|e| format!("cannot read settings.{section}: {e}"))?;
        toml::from_str::<toml::Value>(&settings_source)
            .map_err(|e| format!("settings.{section} is not valid TOML: {e}"))?;
    }

    Ok(manifest)
}

fn run() -> Result<(), String> {
    let mut args = env::args_os();
    let program = args.next().unwrap_or_default();
    let command = args.next().and_then(|s| s.into_string().ok());
    let path = args.next().map(PathBuf::from);

    let command = command.ok_or_else(|| {
        format!(
            "Usage: {} <validate|inspect> <module-directory>",
            Path::new(&program).display()
        )
    })?;
    let path = path.ok_or_else(|| "module directory argument is required".to_string())?;
    if args.next().is_some() {
        return Err("too many arguments".into());
    }

    match command.as_str() {
        "validate" | "inspect" => {
            let manifest = validate_module(&path)?;
            println!("Valid OCM format 1 module");
            println!("Name:    {}", manifest.module.name);
            println!("ID:      {}", manifest.module.id);
            println!("Version: {}", manifest.module.version);
            println!("Desktop: {}", manifest.compatibility.desktop);
            println!("Settings:");
            for section in manifest.settings.keys() {
                println!("  - {section}");
            }
            if command == "inspect" {
                println!("Description: {}", manifest.module.description);
                println!(
                    "Minimum OpenComp version: {}",
                    manifest.compatibility.minimum_opencomp
                );
                println!("Permissions: user scope, no network, no system files, no code execution");
                println!("Backup: required, automatic rollback required");
            }
            println!("Note: validation only. No settings were applied.");
            Ok(())
        }
        _ => Err(format!(
            "unknown command '{command}'. Use 'validate' or 'inspect'."
        )),
    }
}

fn main() {
    if let Err(error) = run() {
        eprintln!("ocm: {error}");
        process::exit(2);
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::{fs, time::SystemTime};

    fn sample_manifest(settings_path: &str, network: bool) -> String {
        format!(
            r#"[module]
format = 1
id = "community.test-module"
name = "Test Module"
version = "1.0.0"
description = "A module used by validator tests."

[compatibility]
desktop = "plasma"
minimum_opencomp = "0.1.0"

[permissions]
scope = "user"
network = {network}
system_files = false
execute_code = false

[backup]
required = true
automatic_rollback = true

[settings]
appearance = "{settings_path}"
"#
        )
    }

    fn temp_module() -> PathBuf {
        let stamp = SystemTime::now()
            .duration_since(SystemTime::UNIX_EPOCH)
            .unwrap()
            .as_nanos();
        let path = env::temp_dir().join(format!("ocm-test-{}-{stamp}", process::id()));
        fs::create_dir_all(path.join("settings")).unwrap();
        fs::write(
            path.join("settings/appearance.toml"),
            "[appearance]\ncolor_scheme = \"BreezeLight\"\n",
        )
        .unwrap();
        path
    }

    #[test]
    fn accepts_safe_module() {
        let root = temp_module();
        fs::write(
            root.join("module.toml"),
            sample_manifest("settings/appearance.toml", false),
        )
        .unwrap();
        assert!(validate_module(&root).is_ok());
        fs::remove_dir_all(root).unwrap();
    }

    #[test]
    fn rejects_network_permission() {
        let root = temp_module();
        fs::write(
            root.join("module.toml"),
            sample_manifest("settings/appearance.toml", true),
        )
        .unwrap();
        assert!(validate_module(&root).is_err());
        fs::remove_dir_all(root).unwrap();
    }

    #[test]
    fn rejects_path_traversal() {
        let root = temp_module();
        fs::write(
            root.join("module.toml"),
            sample_manifest("../outside.toml", false),
        )
        .unwrap();
        assert!(validate_module(&root).is_err());
        fs::remove_dir_all(root).unwrap();
    }

    #[test]
    fn rejects_unknown_settings_section() {
        let root = temp_module();
        let manifest =
            sample_manifest("settings/appearance.toml", false).replace("appearance =", "unknown =");
        fs::write(root.join("module.toml"), manifest).unwrap();
        assert!(validate_module(&root).is_err());
        fs::remove_dir_all(root).unwrap();
    }
}
