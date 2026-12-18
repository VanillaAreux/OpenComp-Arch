use serde::{Deserialize, Serialize};
use std::{
    collections::{BTreeMap, BTreeSet},
    env, fs,
    fs::{File, OpenOptions},
    io::{Read, Write},
    path::{Component, Path, PathBuf},
    process::{self, Command},
    time::{SystemTime, UNIX_EPOCH},
};
use tempfile::TempDir;
use zip::{write::FileOptions, CompressionMethod, ZipArchive, ZipWriter};

const MAX_ENTRIES: usize = 64;
const MAX_TOTAL_SIZE: u64 = 16 * 1024 * 1024;
const MAX_TOML_SIZE: u64 = 128 * 1024;
const MAX_PREVIEW_SIZE: u64 = 4 * 1024 * 1024;
const MISSING: &str = "__OCM_MISSING_7D9A__";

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
#[derive(Debug, Deserialize)]
#[serde(deny_unknown_fields)]
struct AppearanceFile {
    appearance: AppearanceSettings,
}
#[derive(Debug, Deserialize)]
#[serde(deny_unknown_fields)]
struct AppearanceSettings {
    color_scheme: Option<String>,
    icon_theme: Option<String>,
}
struct LoadedModule {
    root: PathBuf,
    manifest: Manifest,
    _temporary: Option<TempDir>,
}
#[derive(Debug, Serialize, Deserialize)]
struct Transaction {
    format: u32,
    id: String,
    created_unix: u64,
    state: String,
    changes: Vec<SettingChange>,
}
#[derive(Debug, Serialize, Deserialize)]
struct SettingChange {
    group: String,
    key: String,
    before: Option<String>,
    after: String,
}

fn validate_id(id: &str) -> bool {
    let segments: Vec<&str> = id.split('.').collect();
    !segments.is_empty() && segments.iter().all(|segment| {
        !segment.is_empty()
            && segment.chars().all(|c| c.is_ascii_lowercase() || c.is_ascii_digit() || c == '-')
            && !segment.starts_with('-')
            && !segment.ends_with('-')
    })
}

fn validate_directory(root: &Path) -> Result<Manifest, String> {
    let root = root.canonicalize().map_err(|e| format!("cannot open module directory: {e}"))?;
    if !root.is_dir() {
        return Err("module path is not a directory".into());
    }
    let manifest_path = root.join("module.toml").canonicalize()
        .map_err(|e| format!("module.toml is missing or unreadable: {e}"))?;
    if !manifest_path.starts_with(&root) || !manifest_path.is_file() {
        return Err("module.toml must be a regular file inside the module directory".into());
    }
    let source = fs::read_to_string(&manifest_path)
        .map_err(|e| format!("cannot read module.toml: {e}"))?;
    let manifest: Manifest = toml::from_str(&source)
        .map_err(|e| format!("invalid module.toml: {e}"))?;

    if manifest.module.format != 1 {
        return Err(format!("unsupported module format {}; this tool supports format 1", manifest.module.format));
    }
    if !validate_id(&manifest.module.id) {
        return Err("module.id must use lowercase dot-separated segments with letters, numbers, and hyphens".into());
    }
    if manifest.module.name.trim().is_empty() || manifest.module.description.trim().is_empty() {
        return Err("module.name and module.description must not be empty".into());
    }
    semver::Version::parse(&manifest.module.version)
        .map_err(|e| format!("module.version is not valid semantic version syntax: {e}"))?;
    semver::Version::parse(&manifest.compatibility.minimum_opencomp)
        .map_err(|e| format!("compatibility.minimum_opencomp is not valid semantic version syntax: {e}"))?;
    if manifest.compatibility.desktop != "plasma" {
        return Err("format 1 currently supports compatibility.desktop = plasma only".into());
    }
    if manifest.permissions.scope != "user" || manifest.permissions.network
        || manifest.permissions.system_files || manifest.permissions.execute_code {
        return Err("format 1 requires user scope and forbids network, system files, and code execution".into());
    }
    if !manifest.backup.required || !manifest.backup.automatic_rollback {
        return Err("format 1 requires backups and automatic rollback".into());
    }
    if manifest.settings.is_empty() {
        return Err("at least one settings file must be declared".into());
    }

    for (section, relative) in &manifest.settings {
        if !matches!(section.as_str(), "appearance" | "panels" | "shortcuts" | "applications") {
            return Err(format!("unsupported settings section: {section}"));
        }
        let relative_path = Path::new(relative);
        if relative_path.is_absolute()
            || relative_path.components().any(|c| !matches!(c, Component::Normal(_)))
            || relative_path.components().next().map(|c| c.as_os_str())
                != Some(std::ffi::OsStr::new("settings"))
            || relative_path.extension().and_then(|e| e.to_str()) != Some("toml") {
            return Err(format!("settings.{section} must be a relative TOML file inside settings/"));
        }
        let canonical = root.join(relative_path).canonicalize()
            .map_err(|e| format!("settings.{section} file is missing or unreadable: {e}"))?;
        if !canonical.starts_with(&root) || !canonical.is_file() {
            return Err(format!("settings.{section} resolves outside the module directory"));
        }
        if fs::metadata(&canonical).map_err(|e| format!("cannot inspect settings.{section}: {e}"))?.len() > MAX_TOML_SIZE {
            return Err(format!("settings.{section} exceeds the 128 KiB limit"));
        }
        let content = fs::read_to_string(&canonical)
            .map_err(|e| format!("cannot read settings.{section}: {e}"))?;
        toml::from_str::<toml::Value>(&content)
            .map_err(|e| format!("settings.{section} is not valid TOML: {e}"))?;
    }
    let preview = root.join("preview.png");
    if preview.exists() {
        let canonical = preview.canonicalize().map_err(|e| format!("cannot inspect preview.png: {e}"))?;
        if !canonical.starts_with(&root) || !canonical.is_file()
            || fs::metadata(canonical).map_err(|e| format!("cannot inspect preview.png: {e}"))?.len() > MAX_PREVIEW_SIZE {
            return Err("preview.png must be a regular in-bundle file no larger than 4 MiB".into());
        }
    }
    Ok(manifest)
}

fn allowed_archive_path(name: &str) -> bool {
    if name.is_empty() || name.contains('\\') || name.starts_with('/') {
        return false;
    }
    let path = Path::new(name);
    if path.components().any(|c| !matches!(c, Component::Normal(_))) {
        return false;
    }
    name == "module.toml" || name == "preview.png"
        || (name.starts_with("settings/") && name.ends_with(".toml"))
}

fn open_module(path: &Path) -> Result<LoadedModule, String> {
    if path.is_dir() {
        let root = path.canonicalize().map_err(|e| format!("cannot open module directory: {e}"))?;
        let manifest = validate_directory(&root)?;
        return Ok(LoadedModule { root, manifest, _temporary: None });
    }
    let file = File::open(path).map_err(|e| format!("cannot open module archive: {e}"))?;
    let mut archive = ZipArchive::new(file).map_err(|e| format!("invalid .ocm ZIP archive: {e}"))?;
    if archive.len() == 0 || archive.len() > MAX_ENTRIES {
        return Err(format!("archive must contain between 1 and {MAX_ENTRIES} files"));
    }
    let temporary = TempDir::new().map_err(|e| format!("cannot create safe extraction directory: {e}"))?;
    let root = temporary.path().to_path_buf();
    let mut total = 0_u64;
    let mut seen = BTreeSet::new();
    for index in 0..archive.len() {
        let mut entry = archive.by_index(index).map_err(|e| format!("cannot read archive entry {index}: {e}"))?;
        if entry.is_dir() {
            return Err("directory entries are not needed in OCM archives; include files only".into());
        }
        if let Some(mode) = entry.unix_mode() {
            if mode & 0o170000 == 0o120000 {
                return Err("symbolic links are forbidden in OCM archives".into());
            }
            if mode & 0o111 != 0 {
                return Err("executable files are forbidden in OCM archives".into());
            }
        }
        let name = entry.name().to_string();
        if !allowed_archive_path(&name) {
            return Err(format!("archive contains an unsupported or unsafe path: {name}"));
        }
        if !seen.insert(name.clone()) {
            return Err(format!("archive contains duplicate path: {name}"));
        }
        let size = entry.size();
        total = total.checked_add(size).ok_or_else(|| "archive size overflow".to_string())?;
        if total > MAX_TOTAL_SIZE {
            return Err("archive expands beyond the 16 MiB safety limit".into());
        }
        if name == "preview.png" && size > MAX_PREVIEW_SIZE {
            return Err("preview.png exceeds the 4 MiB safety limit".into());
        }
        if name.ends_with(".toml") && size > MAX_TOML_SIZE {
            return Err(format!("{name} exceeds the 128 KiB safety limit"));
        }
        let destination = root.join(&name);
        if let Some(parent) = destination.parent() {
            fs::create_dir_all(parent).map_err(|e| format!("cannot create module directory: {e}"))?;
        }
        let mut output = OpenOptions::new().write(true).create_new(true).open(&destination)
            .map_err(|e| format!("cannot safely extract {name}: {e}"))?;
        let mut bytes = Vec::with_capacity(size.min(MAX_TOML_SIZE) as usize);
        entry.read_to_end(&mut bytes).map_err(|e| format!("cannot read {name}: {e}"))?;
        if bytes.len() as u64 != size {
            return Err(format!("archive entry size mismatch: {name}"));
        }
        output.write_all(&bytes).map_err(|e| format!("cannot extract {name}: {e}"))?;
    }
    let manifest = validate_directory(&root)?;
    Ok(LoadedModule { root, manifest, _temporary: Some(temporary) })
}

fn pack_module(source: &Path, output: &Path) -> Result<(), String> {
    if !source.is_dir() {
        return Err("pack expects an extracted module directory".into());
    }
    if output.exists() {
        return Err("output already exists; choose a new filename to avoid overwriting it".into());
    }
    let loaded = open_module(source)?;
    let mut names = BTreeSet::new();
    names.insert("module.toml".to_string());
    for value in loaded.manifest.settings.values() {
        names.insert(value.clone());
    }
    if loaded.root.join("preview.png").is_file() {
        names.insert("preview.png".to_string());
    }
    let file = OpenOptions::new().write(true).create_new(true).open(output)
        .map_err(|e| format!("cannot create archive: {e}"))?;
    let mut writer = ZipWriter::new(file);
    let options = FileOptions::default().compression_method(CompressionMethod::Deflated).unix_permissions(0o644);
    let result = (|| -> Result<(), String> {
        for name in names {
            let mut source_file = File::open(loaded.root.join(&name))
                .map_err(|e| format!("cannot read {name}: {e}"))?;
            writer.start_file(&name, options).map_err(|e| format!("cannot add {name}: {e}"))?;
            std::io::copy(&mut source_file, &mut writer).map_err(|e| format!("cannot write {name}: {e}"))?;
        }
        writer.finish().map_err(|e| format!("cannot finish archive: {e}"))?;
        Ok(())
    })();
    if result.is_err() {
        let _ = fs::remove_file(output);
    }
    result
}

fn print_manifest(manifest: &Manifest, details: bool) {
    println!("Valid OpenComp Module (OCM) format 1 bundle");
    println!("Name:    {}", manifest.module.name);
    println!("ID:      {}", manifest.module.id);
    println!("Version: {}", manifest.module.version);
    println!("Desktop: {}", manifest.compatibility.desktop);
    println!("Settings:");
    for section in manifest.settings.keys() { println!("  - {section}"); }
    if details {
        println!("Description: {}", manifest.module.description);
        println!("Minimum OpenComp version: {}", manifest.compatibility.minimum_opencomp);
        println!("Permissions: user scope, no network, no system files, no code execution");
        println!("Backup: required, automatic rollback required");
    }
}

fn safe_setting_value(value: &str) -> bool {
    !value.is_empty() && value.len() <= 96
        && value.chars().all(|c| c.is_ascii_alphanumeric() || matches!(c, ' ' | '-' | '_' | '.'))
        && !value.starts_with(' ') && !value.ends_with(' ')
}
fn home() -> Result<PathBuf, String> {
    env::var_os("HOME").map(PathBuf::from).ok_or_else(|| "HOME is not set; OCM needs a user session".into())
}
fn kde_file() -> Result<PathBuf, String> {
    let path = home()?.join(".config/kdeglobals");
    fs::create_dir_all(path.parent().ok_or("invalid KDE config path")?)
        .map_err(|e| format!("cannot create KDE configuration directory: {e}"))?;
    Ok(path)
}
fn read_setting(file: &Path, group: &str, key: &str) -> Result<Option<String>, String> {
    let output = Command::new("kreadconfig6")
        .arg("--file").arg(file).arg("--group").arg(group).arg("--key").arg(key).arg("--default").arg(MISSING)
        .output().map_err(|_| "OCM applying appearance requires KDE's kreadconfig6 command".to_string())?;
    if !output.status.success() { return Err("kreadconfig6 could not read the current KDE setting".into()); }
    let value = String::from_utf8(output.stdout).map_err(|_| "KDE returned a non-UTF-8 setting value".to_string())?;
    let value = value.trim_end_matches('\n').trim_end_matches('\r').to_string();
    Ok(if value == MISSING { None } else { Some(value) })
}
fn write_setting(file: &Path, group: &str, key: &str, value: Option<&str>) -> Result<(), String> {
    let mut command = Command::new("kwriteconfig6");
    command.arg("--file").arg(file).arg("--group").arg(group).arg("--key").arg(key);
    if let Some(value) = value { command.arg(value); } else { command.arg("--delete"); }
    let status = command.status().map_err(|_| "OCM applying appearance requires KDE's kwriteconfig6 command".to_string())?;
    if !status.success() { return Err(format!("kwriteconfig6 failed while updating {group}/{key}")); }
    Ok(())
}
fn transaction_dir() -> Result<PathBuf, String> {
    let dir = home()?.join(".local/share/ocm/transactions");
    fs::create_dir_all(&dir).map_err(|e| format!("cannot create OCM transaction directory: {e}"))?;
    Ok(dir)
}
fn valid_transaction_id(id: &str) -> bool {
    !id.is_empty() && id.len() <= 80 && id.chars().all(|c| c.is_ascii_alphanumeric() || c == '-' || c == '_')
}
fn save_transaction(transaction: &Transaction) -> Result<(), String> {
    let dir = transaction_dir()?;
    let path = dir.join(format!("{}.json", transaction.id));
    let temporary = dir.join(format!(".{}.tmp", transaction.id));
    let bytes = serde_json::to_vec_pretty(transaction).map_err(|e| format!("cannot encode transaction: {e}"))?;
    let mut output = OpenOptions::new().write(true).create(true).truncate(true).open(&temporary)
        .map_err(|e| format!("cannot open transaction staging file: {e}"))?;
    output.write_all(&bytes).map_err(|e| format!("cannot write transaction: {e}"))?;
    output.sync_all().map_err(|e| format!("cannot sync transaction journal: {e}"))?;
    drop(output);
    fs::rename(&temporary, &path).map_err(|e| format!("cannot save transaction: {e}"))?;
    File::open(&dir).and_then(|directory| directory.sync_all())
        .map_err(|e| format!("cannot sync transaction directory: {e}"))?;
    Ok(())
}
fn reverse_transaction(transaction: &mut Transaction, file: &Path) -> Result<Vec<String>, String> {
    let mut conflicts = Vec::new();
    for change in transaction.changes.iter().rev() {
        if read_setting(file, &change.group, &change.key)?.as_deref() != Some(change.after.as_str()) {
            conflicts.push(format!("{}/{}", change.group, change.key));
            continue;
        }
        write_setting(file, &change.group, &change.key, change.before.as_deref())?;
        if read_setting(file, &change.group, &change.key)? != change.before {
            conflicts.push(format!("{}/{} (restore verification failed)", change.group, change.key));
        }
    }
    transaction.state = if conflicts.is_empty() { "rolled_back".into() } else { "rollback_conflicts".into() };
    save_transaction(transaction)?;
    Ok(conflicts)
}
fn apply_module(path: &Path) -> Result<(), String> {
    let loaded = open_module(path)?;
    let appearance_path = loaded.manifest.settings.get("appearance")
        .ok_or_else(|| "this first OCM apply engine supports appearance settings only".to_string())?;
    if loaded.manifest.settings.keys().any(|key| key != "appearance") {
        return Err("this module also declares settings not yet supported by the first apply engine; no changes were made".into());
    }
    let source = fs::read_to_string(loaded.root.join(appearance_path))
        .map_err(|e| format!("cannot read appearance settings: {e}"))?;
    let settings: AppearanceFile = toml::from_str(&source)
        .map_err(|e| format!("invalid appearance settings: {e}"))?;
    let mut requested = Vec::new();
    if let Some(value) = settings.appearance.color_scheme {
        if !safe_setting_value(&value) { return Err("appearance.color_scheme contains unsupported characters or is too long".into()); }
        requested.push(("General".to_string(), "ColorScheme".to_string(), value));
    }
    if let Some(value) = settings.appearance.icon_theme {
        if !safe_setting_value(&value) { return Err("appearance.icon_theme contains unsupported characters or is too long".into()); }
        requested.push(("Icons".to_string(), "Theme".to_string(), value));
    }
    if requested.is_empty() { return Err("appearance.toml does not contain a supported setting".into()); }

    let file = kde_file()?;
    let mut changes = Vec::new();
    for (group, key, after) in requested {
        let before = read_setting(&file, &group, &key)?;
        if before.as_deref() != Some(after.as_str()) {
            changes.push(SettingChange { group, key, before, after });
        }
    }
    if changes.is_empty() {
        println!("No changes needed; the requested appearance is already active.");
        return Ok(());
    }

    let now = SystemTime::now().duration_since(UNIX_EPOCH)
        .map_err(|e| format!("system clock error: {e}"))?;
    let mut transaction = Transaction {
        format: 1,
        id: format!("{}-{}-{:x}", now.as_secs(), process::id(), now.as_nanos()),
        created_unix: now.as_secs(),
        state: "applying".into(),
        changes,
    };
    save_transaction(&transaction)?;

    for index in 0..transaction.changes.len() {
        let change = &transaction.changes[index];
        let write_result = write_setting(&file, &change.group, &change.key, Some(&change.after));
        let verified = if write_result.is_ok() {
            read_setting(&file, &change.group, &change.key)
                .map(|value| value.as_deref() == Some(change.after.as_str()))
                .unwrap_or(false)
        } else { false };
        if !verified {
            let reason = write_result.err().unwrap_or_else(|| "KDE did not retain a requested setting".into());
            transaction.changes.truncate(index + 1);
            return match reverse_transaction(&mut transaction, &file) {
                Ok(conflicts) if conflicts.is_empty() => Err(format!("{reason}; earlier changes were rolled back")),
                Ok(conflicts) => Err(format!("{reason}; rollback conflicts: {}", conflicts.join(", "))),
                Err(error) => Err(format!("{reason}; automatic rollback failed: {error}")),
            };
        }
    }
    transaction.state = "applied".into();
    save_transaction(&transaction)?;
    println!("Applied: {}", loaded.manifest.module.name);
    println!("Transaction: {}", transaction.id);
    println!("Rollback with: ocm rollback {}", transaction.id);
    Ok(())
}
fn rollback(id: &str) -> Result<(), String> {
    if !valid_transaction_id(id) { return Err("invalid transaction ID".into()); }
    let path = transaction_dir()?.join(format!("{id}.json"));
    let source = fs::read_to_string(&path).map_err(|e| format!("cannot read transaction: {e}"))?;
    let mut transaction: Transaction = serde_json::from_str(&source)
        .map_err(|e| format!("invalid transaction journal: {e}"))?;
    if transaction.format != 1 || transaction.id != id { return Err("transaction journal identity or format does not match".into()); }
    if transaction.state == "rolled_back" { return Err("this transaction has already been rolled back".into()); }
    let conflicts = reverse_transaction(&mut transaction, &kde_file()?)?;
    if conflicts.is_empty() {
        println!("Rollback completed for transaction {id}.");
        Ok(())
    } else {
        Err(format!("rollback preserved settings changed after application: {}", conflicts.join(", ")))
    }
}
fn history() -> Result<(), String> {
    let mut transactions = Vec::new();
    for entry in fs::read_dir(transaction_dir()?).map_err(|e| format!("cannot list transactions: {e}"))? {
        let entry = entry.map_err(|e| format!("cannot read transaction listing: {e}"))?;
        if entry.path().extension().and_then(|e| e.to_str()) != Some("json") { continue; }
        let source = fs::read_to_string(entry.path()).map_err(|e| format!("cannot read transaction: {e}"))?;
        if let Ok(transaction) = serde_json::from_str::<Transaction>(&source) { transactions.push(transaction); }
    }
    transactions.sort_by_key(|transaction| transaction.created_unix);
    if transactions.is_empty() { println!("No OCM transactions found."); return Ok(()); }
    for transaction in transactions.iter().rev().take(15) {
        println!("{}\t{}\t{}", transaction.id, transaction.state, transaction.changes.len());
    }
    Ok(())
}

fn run() -> Result<(), String> {
    let args: Vec<String> = env::args().skip(1).collect();
    match args.first().map(String::as_str).unwrap_or("help") {
        "help" | "--help" | "-h" => {
            println!("OpenComp Module Manager (OCM)");
            println!("  ocm validate <module-directory|file.ocm>");
            println!("  ocm inspect <module-directory|file.ocm>");
            println!("  ocm pack <module-directory> <output.ocm>");
            println!("  ocm apply <module-directory|file.ocm>");
            println!("  ocm history");
            println!("  ocm rollback <transaction-id>");
            println!("Format 1 applies only allowlisted KDE appearance settings.");
            Ok(())
        }
        command @ ("validate" | "inspect") => {
            if args.len() != 2 { return Err(format!("Usage: ocm {command} <module-directory|file.ocm>")); }
            let loaded = open_module(Path::new(&args[1]))?;
            print_manifest(&loaded.manifest, command == "inspect");
            println!("Validation only. No settings were applied.");
            Ok(())
        }
        "pack" => {
            if args.len() != 3 { return Err("Usage: ocm pack <module-directory> <output.ocm>".into()); }
            let output = Path::new(&args[2]);
            if output.extension().and_then(|e| e.to_str()) != Some("ocm") { return Err("the archive filename must end in .ocm".into()); }
            pack_module(Path::new(&args[1]), output)?;
            println!("Created OCM archive: {}", output.display());
            Ok(())
        }
        "apply" => {
            if args.len() != 2 { return Err("Usage: ocm apply <module-directory|file.ocm>".into()); }
            apply_module(Path::new(&args[1]))
        }
        "rollback" => {
            if args.len() != 2 { return Err("Usage: ocm rollback <transaction-id>".into()); }
            rollback(&args[1])
        }
        "history" => {
            if args.len() != 1 { return Err("Usage: ocm history".into()); }
            history()
        }
        other => Err(format!("unknown command '{other}'. Run 'ocm help' for usage.")),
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
    use std::io::Write;

    fn sample_manifest(settings_path: &str, network: bool) -> String {
        format!(r#"[module]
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
"#)
    }
    fn sample_module() -> TempDir {
        let root = tempfile::tempdir().unwrap();
        fs::create_dir_all(root.path().join("settings")).unwrap();
        fs::write(root.path().join("settings/appearance.toml"),
            "[appearance]\ncolor_scheme = \"OpenComp-Ember\"\nicon_theme = \"breeze-dark\"\n").unwrap();
        fs::write(root.path().join("module.toml"),
            sample_manifest("settings/appearance.toml", false)).unwrap();
        root
    }
    #[test]
    fn accepts_safe_module() {
        let root = sample_module();
        assert!(validate_directory(root.path()).is_ok());
    }
    #[test]
    fn rejects_network_permission() {
        let root = sample_module();
        fs::write(root.path().join("module.toml"),
            sample_manifest("settings/appearance.toml", true)).unwrap();
        assert!(validate_directory(root.path()).is_err());
    }
    #[test]
    fn rejects_path_traversal_in_manifest() {
        let root = sample_module();
        fs::write(root.path().join("module.toml"),
            sample_manifest("../outside.toml", false)).unwrap();
        assert!(validate_directory(root.path()).is_err());
    }
    #[test]
    fn rejects_unknown_settings_section() {
        let root = sample_module();
        let manifest = sample_manifest("settings/appearance.toml", false).replace("appearance =", "unknown =");
        fs::write(root.path().join("module.toml"), manifest).unwrap();
        assert!(validate_directory(root.path()).is_err());
    }
    #[test]
    fn packs_and_validates_ocm_archive() {
        let root = sample_module();
        let archive = root.path().join("roundtrip.ocm");
        pack_module(root.path(), &archive).unwrap();
        let loaded = open_module(&archive).unwrap();
        assert_eq!(loaded.manifest.module.id, "community.test-module");
    }
    #[test]
    fn rejects_archive_path_traversal() {
        let root = tempfile::tempdir().unwrap();
        let path = root.path().join("unsafe.ocm");
        let mut writer = ZipWriter::new(File::create(&path).unwrap());
        writer.start_file("../escape.toml", FileOptions::default()).unwrap();
        writer.write_all(b"[bad]\n").unwrap();
        writer.finish().unwrap();
        assert!(open_module(&path).is_err());
        assert!(!root.path().join("escape.toml").exists());
    }
    #[test]
    fn rejects_unknown_appearance_keys() {
        assert!(toml::from_str::<AppearanceFile>("[appearance]\nrun_command = \"touch /tmp/nope\"\n").is_err());
    }
    #[test]
    fn limits_setting_values() {
        assert!(!safe_setting_value("Breeze; rm -rf"));
        assert!(!safe_setting_value("../outside"));
        assert!(safe_setting_value("OpenComp-Ember"));
    }
}
