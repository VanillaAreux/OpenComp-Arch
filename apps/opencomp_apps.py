#!/usr/bin/env python3
"""OpenComp's lightweight Ember desktop suite.

The apps intentionally use Python's standard library so the desktop stays small,
quick to start, and easy to audit.
"""
from __future__ import annotations

import os
import pathlib
import re
import shutil
import subprocess
import sys
import time
import tkinter as tk
from tkinter import ttk, messagebox, filedialog

HOME = pathlib.Path.home()
NOTES_DIR = HOME / "Documents" / "OpenComp Notes"
BG = "#101116"
SURFACE = "#181b22"
CARD = "#20242d"
CARD_HOVER = "#292f3a"
LINE = "#303641"
FG = "#f4f3f1"
MUTED = "#9ba2ad"
EMBER = "#ff7838"
EMBER_SOFT = "#3b251d"
GREEN = "#8bc9a1"
FONT = "Noto Sans"


def launch(*args: str) -> None:
    try:
        subprocess.Popen(args, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
                         start_new_session=True)
    except (OSError, subprocess.SubprocessError) as exc:
        messagebox.showerror("OpenComp", str(exc))


def read_meminfo() -> tuple[int, int]:
    values = {}
    try:
        for line in pathlib.Path("/proc/meminfo").read_text().splitlines():
            key, value = line.split(":", 1)
            values[key] = int(value.strip().split()[0]) * 1024
        return values.get("MemTotal", 0), values.get("MemAvailable", 0)
    except (OSError, ValueError, IndexError):
        return 0, 0


def disk_stats() -> tuple[int, int]:
    usage = shutil.disk_usage("/")
    return usage.used, usage.total


def uptime_text() -> str:
    try:
        seconds = int(float(pathlib.Path("/proc/uptime").read_text().split()[0]))
        days, seconds = divmod(seconds, 86400)
        hours, minutes = divmod(seconds, 3600)
        return f"{days}d  {hours}h  {minutes // 60}m" if days else f"{hours}h  {minutes // 60}m"
    except (OSError, ValueError, IndexError):
        return "Unavailable"


class OpenCompUI:
    def __init__(self, title: str, subtitle: str, size: str = "920x700"):
        self.root = tk.Tk()
        self.root.title(f"{title}  ·  OpenComp")
        self.root.geometry(size)
        self.root.minsize(700, 540)
        self.root.configure(bg=BG)
        self.style = ttk.Style(self.root)
        self.style.theme_use("clam")
        self.style.configure(".", background=BG, foreground=FG, font=(FONT, 10))
        self.style.configure("TFrame", background=BG)
        self.style.configure("Surface.TFrame", background=SURFACE)
        self.style.configure("Card.TFrame", background=CARD)
        self.style.configure("TLabel", background=BG, foreground=FG)
        self.style.configure("Muted.TLabel", background=BG, foreground=MUTED)
        self.style.configure("Card.TLabel", background=CARD, foreground=FG)
        self.style.configure("CardMuted.TLabel", background=CARD, foreground=MUTED)
        self.style.configure("Eyebrow.TLabel", background=BG, foreground=EMBER,
                             font=(FONT, 9, "bold"))
        self.style.configure("Hero.TLabel", background=BG, foreground=FG,
                             font=(FONT, 27, "bold"))
        self.style.configure("Section.TLabel", background=BG, foreground=FG,
                             font=(FONT, 14, "bold"))
        self.style.configure("TButton", background=CARD, foreground=FG,
                             borderwidth=0, padding=(13, 9), font=(FONT, 9, "bold"))
        self.style.map("TButton", background=[("active", CARD_HOVER)])
        self.style.configure("Accent.TButton", background=EMBER, foreground="#171310",
                             padding=(15, 10), font=(FONT, 9, "bold"))
        self.style.map("Accent.TButton", background=[("active", "#ff9665")])
        self.style.configure("TEntry", fieldbackground=SURFACE, foreground=FG,
                             insertcolor=FG, bordercolor=LINE, padding=10)
        self.style.configure("TCombobox", fieldbackground=SURFACE, foreground=FG,
                             arrowcolor=EMBER, padding=8)
        self.style.configure("Treeview", background=SURFACE, fieldbackground=SURFACE,
                             foreground=FG, rowheight=31, borderwidth=0)
        self.style.configure("Treeview.Heading", background=CARD, foreground=MUTED,
                             relief="flat", padding=8)
        self.style.map("Treeview", background=[("selected", EMBER_SOFT)],
                       foreground=[("selected", FG)])
        outer = ttk.Frame(self.root, padding=(28, 24))
        outer.pack(fill="both", expand=True)
        header = ttk.Frame(outer)
        header.pack(fill="x", pady=(0, 22))
        ttk.Label(header, text="OPENCOMP     /     EMBER EDITION", style="Eyebrow.TLabel").pack(anchor="w")
        ttk.Label(outer, text=title, style="Hero.TLabel").pack(anchor="w")
        ttk.Label(outer, text=subtitle, style="Muted.TLabel").pack(anchor="w", pady=(5, 0))
        self.body = ttk.Frame(outer)
        self.body.pack(fill="both", expand=True)
        footer = ttk.Frame(outer)
        footer.pack(fill="x", pady=(18, 0))
        ttk.Separator(footer).pack(fill="x", pady=(0, 10))
        ttk.Label(footer, text="OPENCOMP ARCH  /  OPEN. MODULAR. YOURS.",
                  style="Muted.TLabel").pack(side="left")
        ttk.Label(footer, text="GRAPHITE  +  EMBER", style="Eyebrow.TLabel").pack(side="right")

    def run(self):
        self.root.mainloop()


def card(parent, title, detail, action, column, row, badge="OPEN"):
    frame = ttk.Frame(parent, style="Card.TFrame", padding=17)
    frame.grid(column=column, row=row, sticky="nsew", padx=6, pady=6)
    ttk.Label(frame, text=badge, background=CARD, foreground=EMBER,
              font=(FONT, 8, "bold")).pack(anchor="w")
    ttk.Label(frame, text=title, style="Card.TLabel",
              font=(FONT, 14, "bold")).pack(anchor="w", pady=(8, 3))
    ttk.Label(frame, text=detail, style="CardMuted.TLabel",
              wraplength=230, justify="left").pack(anchor="w", pady=(0, 14))
    ttk.Button(frame, text="Launch  ↗", style="Accent.TButton",
               command=action).pack(anchor="w")


def home():
    ui = OpenCompUI("A desktop with a point of view",
                    "Your workspace, your tools, and a little more breathing room.")
    top = ttk.Frame(ui.body, style="Surface.TFrame", padding=20)
    top.pack(fill="x", pady=(0, 17))
    left = ttk.Frame(top, style="Surface.TFrame")
    left.pack(side="left", fill="x", expand=True)
    ttk.Label(left, text="GOOD TO SEE YOU", background=SURFACE,
              foreground=EMBER, font=(FONT, 8, "bold")).pack(anchor="w")
    ttk.Label(left, text=time.strftime("%A, %B %-d"),
              background=SURFACE, foreground=FG,
              font=(FONT, 21, "bold")).pack(anchor="w", pady=(5, 2))
    ttk.Label(left, text="A calm place to get things done.",
              background=SURFACE, foreground=MUTED).pack(anchor="w")
    total, available = read_meminfo()
    used = total - available
    _, disk_total = disk_stats()
    ttk.Label(top, text=f"MEMORY\n{used / 1024**3:.1f} / {total / 1024**3:.1f} GB\n\nROOT DISK\n{disk_total / 1e9:.0f} GB",
              background=SURFACE, foreground=FG, justify="right",
              font=(FONT, 10, "bold")).pack(side="right", padx=(14, 0))
    ttk.Label(ui.body, text="YOUR WORKSPACE", style="Eyebrow.TLabel").pack(anchor="w", pady=(0, 5))
    grid = ttk.Frame(ui.body)
    grid.pack(fill="both", expand=True)
    for i in range(3):
        grid.columnconfigure(i, weight=1)
    entries = [
        ("Settings", "Shape the look and feel of your desktop.", lambda: launch("opencomp-app", "settings"), "PERSONALIZE"),
        ("App Hub", "Bring Linux, Windows, and Android apps together.", lambda: launch("opencomp-bridge"), "COMPATIBILITY"),
        ("Software Store", "Explore packages from your configured repositories.", lambda: launch("opencomp-app", "store"), "DISCOVER"),
        ("System Monitor", "See memory, processor activity, and storage.", lambda: launch("opencomp-app", "monitor"), "SYSTEM"),
        ("Notes", "Keep quick thoughts in local Markdown files.", lambda: launch("opencomp-app", "notes"), "CREATE"),
        ("Module Manager", "Inspect and apply reversible OCM modules.", lambda: launch("opencomp-ocm-manager"), "MODULARITY"),
    ]
    for i, item in enumerate(entries):
        card(grid, *item[:3], i % 3, i // 3, item[3])
    ttk.Label(ui.body, text="TIP   ·   Super + Space opens apps   /   Super + Enter opens the terminal",
              style="Muted.TLabel").pack(anchor="w", pady=(12, 0))
    ui.run()


def settings():
    ui = OpenCompUI("Make it yours", "A small control room for the OpenComp desktop.")
    current = "Dark"
    gtk_file = HOME / ".config/gtk-3.0/settings.ini"
    if gtk_file.exists() and "gtk-application-prefer-dark-theme=0" in gtk_file.read_text(errors="ignore"):
        current = "Light"
    panel = ttk.Frame(ui.body, style="Card.TFrame", padding=20)
    panel.pack(fill="x", pady=(0, 12))
    ttk.Label(panel, text="APPEARANCE", background=CARD, foreground=EMBER,
              font=(FONT, 9, "bold")).pack(anchor="w")
    ttk.Label(panel, text="Choose your canvas", style="Card.TLabel",
              font=(FONT, 16, "bold")).pack(anchor="w", pady=(6, 3))
    ttk.Label(panel, text="Controls the GTK application preference. Some applications keep their own theme setting.",
              style="CardMuted.TLabel", wraplength=720).pack(anchor="w", pady=(0, 12))
    theme = tk.StringVar(value=current)
    ttk.Combobox(panel, textvariable=theme, values=("Dark", "Light"),
                 state="readonly", width=18).pack(anchor="w")
    def apply_theme():
        value = "1" if theme.get() == "Dark" else "0"
        for version in ("gtk-3.0", "gtk-4.0"):
            target = HOME / ".config" / version / "settings.ini"
            target.parent.mkdir(parents=True, exist_ok=True)
            old = target.read_text(errors="ignore") if target.exists() else ""
            lines = [line for line in old.splitlines()
                     if not line.startswith("gtk-application-prefer-dark-theme=")]
            if "[Settings]" not in lines:
                lines.insert(0, "[Settings]")
            lines.append(f"gtk-application-prefer-dark-theme={value}")
            target.write_text("\n".join(lines) + "\n")
        messagebox.showinfo("Appearance updated",
                            "Your GTK preference has been saved. Reopen applications to see the change.")
    ttk.Button(panel, text="Apply appearance", style="Accent.TButton",
               command=apply_theme).pack(anchor="w", pady=(12, 0))
    ttk.Label(ui.body, text="DEVICE TOOLS", style="Eyebrow.TLabel").pack(anchor="w", pady=(8, 7))
    tools = ttk.Frame(ui.body)
    tools.pack(fill="x")
    actions = [
        ("Network", "nm-connection-editor"), ("Bluetooth", "blueman-manager"),
        ("Audio", "pavucontrol"), ("Driver Assistant", "opencomp-driver-assistant"),
        ("Hardware report", "foot -e opencomp-hardware-report"),
        ("Module Manager", "opencomp-ocm-manager"),
    ]
    for i, (label, command) in enumerate(actions):
        ttk.Button(tools, text=label, command=lambda c=command: launch(*c.split())).grid(
            row=i // 3, column=i % 3, sticky="ew", padx=5, pady=5)
    for i in range(3):
        tools.columnconfigure(i, weight=1)
    ui.run()


def notes():
    NOTES_DIR.mkdir(parents=True, exist_ok=True)
    ui = OpenCompUI("Notes, kept local", "Plain Markdown files. No account, sync service, or lock-in.", "960x720")
    split = ttk.Panedwindow(ui.body, orient="horizontal")
    split.pack(fill="both", expand=True)
    side = ttk.Frame(split, style="Surface.TFrame", padding=12)
    editor = ttk.Frame(split, padding=(14, 0, 0, 0))
    split.add(side, weight=1)
    split.add(editor, weight=4)
    ttk.Label(side, text="YOUR NOTES", background=SURFACE, foreground=EMBER,
              font=(FONT, 9, "bold")).pack(anchor="w", pady=(2, 10))
    listing = tk.Listbox(side, bg=SURFACE, fg=FG, selectbackground=EMBER_SOFT,
                         selectforeground=FG, relief="flat", borderwidth=0,
                         highlightthickness=0, activestyle="none", font=(FONT, 10))
    listing.pack(fill="both", expand=True)
    filename = tk.StringVar(value="Untitled.md")
    ttk.Entry(editor, textvariable=filename).pack(fill="x", pady=(0, 9))
    text_box = tk.Text(editor, bg=CARD, fg=FG, insertbackground=FG, selectbackground=EMBER_SOFT,
                       relief="flat", borderwidth=0, padx=17, pady=15, wrap="word",
                       undo=True, font=("DejaVu Sans Mono", 10), spacing1=3, spacing3=5)
    text_box.pack(fill="both", expand=True)
    status = tk.StringVar(value="Saved locally in Documents / OpenComp Notes")
    ttk.Label(editor, textvariable=status, style="Muted.TLabel").pack(anchor="w", pady=(8, 0))
    active = {"path": None}
    def refresh(select_name=None):
        files = sorted(NOTES_DIR.glob("*.md"), key=lambda p: p.name.lower())
        listing.delete(0, "end")
        for file in files:
            listing.insert("end", file.name)
        if select_name:
            for index, file in enumerate(files):
                if file.name == select_name:
                    listing.selection_set(index)
                    break
    def load(event=None):
        selected = listing.curselection()
        if not selected:
            return
        name = listing.get(selected[0])
        target = NOTES_DIR / name
        try:
            text_box.delete("1.0", "end")
            text_box.insert("1.0", target.read_text(errors="replace"))
            filename.set(name)
            active["path"] = target
            status.set(f"Opened {name}")
        except OSError as exc:
            messagebox.showerror("Notes", str(exc))
    def save():
        name = pathlib.Path(filename.get()).name.strip()
        if not name or name in (".", ".."):
            messagebox.showwarning("Notes", "Choose a valid note filename.")
            return
        if not name.lower().endswith(".md"):
            name += ".md"
        target = NOTES_DIR / name
        if target.exists() and target != active["path"]:
            if not messagebox.askyesno("Replace note?", f"{name} already exists. Replace it?"):
                return
        try:
            target.write_text(text_box.get("1.0", "end-1c"))
            active["path"] = target
            filename.set(name)
            status.set(f"Saved · {name}")
            refresh(name)
        except OSError as exc:
            messagebox.showerror("Notes", str(exc))
    def new():
        active["path"] = None
        filename.set("Untitled.md")
        text_box.delete("1.0", "end")
        listing.selection_clear(0, "end")
        status.set("New note · not saved yet")
        text_box.focus_set()
    listing.bind("<<ListboxSelect>>", load)
    ttk.Button(side, text="+ New note", style="Accent.TButton", command=new).pack(fill="x", pady=(10, 0))
    ttk.Button(editor, text="Save note", style="Accent.TButton", command=save).pack(anchor="e", pady=(9, 0))
    refresh()
    ui.run()


def monitor():
    ui = OpenCompUI("System pulse", "A live look at the machine beneath your workspace.", "900x690")
    metrics = {}
    bars = {}
    grid = ttk.Frame(ui.body)
    grid.pack(fill="x")
    specs = [("cpu", "PROCESSOR", "Reading…"), ("memory", "MEMORY", "Reading…"),
             ("disk", "ROOT STORAGE", "Reading…"), ("uptime", "UPTIME", "Reading…")]
    for i, (key, label, value) in enumerate(specs):
        box = ttk.Frame(grid, style="Card.TFrame", padding=17)
        box.grid(row=i // 2, column=i % 2, sticky="nsew", padx=6, pady=6)
        ttk.Label(box, text=label, background=CARD, foreground=EMBER,
                  font=(FONT, 8, "bold")).pack(anchor="w")
        metrics[key] = ttk.Label(box, text=value, style="Card.TLabel",
                                 font=(FONT, 19, "bold"))
        metrics[key].pack(anchor="w", pady=(9, 5))
        if key != "uptime":
            bars[key] = ttk.Progressbar(box, maximum=100, mode="determinate")
            bars[key].pack(fill="x", pady=(4, 0))
    for i in range(2):
        grid.columnconfigure(i, weight=1)
    details = ttk.Frame(ui.body, style="Surface.TFrame", padding=17)
    details.pack(fill="both", expand=True, pady=(12, 0))
    ttk.Label(details, text="SYSTEM DETAILS", background=SURFACE,
              foreground=EMBER, font=(FONT, 9, "bold")).pack(anchor="w")
    detail = ttk.Label(details, text="", background=SURFACE, foreground=MUTED,
                       justify="left", font=("DejaVu Sans Mono", 9))
    detail.pack(anchor="w", pady=(10, 0))
    previous = {"cpu": None}
    def refresh():
        try:
            raw = pathlib.Path("/proc/stat").read_text().splitlines()[0].split()[1:]
            nums = [int(x) for x in raw]
            idle = nums[3] + (nums[4] if len(nums) > 4 else 0)
            total = sum(nums)
            if previous["cpu"] is None:
                cpu = 0
            else:
                dt = total - previous["cpu"][0]
                di = idle - previous["cpu"][1]
                cpu = max(0, min(100, (dt - di) / dt * 100)) if dt else 0
            previous["cpu"] = (total, idle)
            metrics["cpu"].configure(text=f"{cpu:.0f}% active")
            bars["cpu"]["value"] = cpu
        except (OSError, ValueError, IndexError):
            metrics["cpu"].configure(text="Unavailable")
        total_mem, available = read_meminfo()
        if total_mem:
            used = total_mem - available
            pct = used / total_mem * 100
            metrics["memory"].configure(text=f"{used / 1024**3:.1f} / {total_mem / 1024**3:.1f} GB")
            bars["memory"]["value"] = pct
        used_disk, total_disk = disk_stats()
        pct_disk = used_disk / total_disk * 100
        metrics["disk"].configure(text=f"{pct_disk:.0f}% used")
        bars["disk"]["value"] = pct_disk
        metrics["uptime"].configure(text=uptime_text())
        cpu_name = "Unknown"
        try:
            cpu_name = next((line.split(":", 1)[1].strip() for line in pathlib.Path("/proc/cpuinfo").read_text().splitlines()
                             if line.startswith("model name")), cpu_name)
        except OSError:
            pass
        detail.configure(text=f"CPU     {cpu_name}\nKERNEL  {os.uname().release}\nHOST    {os.uname().nodename}\nDISK    {shutil.disk_usage('/').free / 1e9:.1f} GB available")
        ui.root.after(2500, refresh)
    refresh()
    ui.run()


def store():
    ui = OpenCompUI("Find your next app", "Search official Arch repositories. Review every install before authorizing it.", "1000x720")
    searchbar = ttk.Frame(ui.body)
    searchbar.pack(fill="x", pady=(0, 12))
    query = tk.StringVar()
    entry = ttk.Entry(searchbar, textvariable=query)
    entry.pack(side="left", fill="x", expand=True, padx=(0, 8))
    tree = ttk.Treeview(ui.body, columns=("package", "version", "description"),
                        show="headings", selectmode="browse")
    for key, label, width in (("package", "PACKAGE", 190), ("version", "VERSION", 120),
                              ("description", "DESCRIPTION", 560)):
        tree.heading(key, text=label)
        tree.column(key, width=width, anchor="w")
    tree.pack(fill="both", expand=True)
    status = tk.StringVar(value="Search by package name or a short description.")
    ttk.Label(ui.body, textvariable=status, style="Muted.TLabel").pack(anchor="w", pady=9)
    found = {}
    def search():
        term = query.get().strip()
        if not term or len(term) > 80:
            status.set("Enter a search term of 1 to 80 characters.")
            return
        status.set("Searching configured repositories…")
        tree.delete(*tree.get_children())
        found.clear()
        def worker():
            try:
                proc = subprocess.run(["pacman", "-Ss", term], capture_output=True,
                                      text=True, timeout=40, check=False)
                lines = proc.stdout.splitlines()
                rows = []
                i = 0
                while i < len(lines):
                    match = re.match(r"^([^/\s]+)/([^\s]+)\s+([^\s]+)", lines[i])
                    if match:
                        desc = lines[i + 1].strip() if i + 1 < len(lines) else ""
                        rows.append((match.group(2), match.group(3), desc))
                        i += 2
                    else:
                        i += 1
                def show():
                    for package, version, desc in rows[:150]:
                        iid = tree.insert("", "end", values=(package, version, desc))
                        found[iid] = package
                    status.set(f"{len(rows)} result(s). Select a package to review an installation.")
                ui.root.after(0, show)
            except (OSError, subprocess.SubprocessError) as exc:
                ui.root.after(0, lambda err=exc: status.set(f"Search failed: {err}"))
        import threading
        threading.Thread(target=worker, daemon=True).start()
    def install():
        selected = tree.selection()
        if not selected:
            messagebox.showinfo("Software Store", "Select a package first.")
            return
        package = found[selected[0]]
        if not messagebox.askyesno("Review installation",
                                   f"Install {package} from your configured repositories?\n\n"
                                   "The system authorization prompt will show the package transaction."):
            return
        if not shutil.which("pkexec"):
            messagebox.showerror("Authorization unavailable",
                                 "pkexec is not installed. No package changes were made.")
            return
        try:
            subprocess.Popen(["foot", "--title=OpenComp package install", "pkexec",
                              "pacman", "-S", "--needed", package],
                             start_new_session=True)
            status.set(f"Opened the authorized installer for {package}.")
        except OSError as exc:
            messagebox.showerror("Could not start installation", str(exc))
    ttk.Button(searchbar, text="Search", style="Accent.TButton", command=search).pack(side="left")
    ttk.Button(ui.body, text="Install selected package", command=install).pack(anchor="w", pady=(10, 0))
    entry.bind("<Return>", lambda _event: search())
    ui.run()


def main():
    app = sys.argv[1] if len(sys.argv) > 1 else "home"
    apps = {"home": home, "settings": settings, "notes": notes,
            "monitor": monitor, "store": store}
    if app not in apps:
        raise SystemExit("Usage: opencomp-app {home|settings|store|monitor|notes}")
    apps[app]()


if __name__ == "__main__":
    main()
