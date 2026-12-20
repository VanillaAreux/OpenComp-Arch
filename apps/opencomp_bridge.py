#!/usr/bin/env python3
"""OpenComp App Hub: install and launch common cross-platform app packages."""
import os
import pathlib
import shutil
import stat
import subprocess
import sys
import tkinter as tk
from tkinter import ttk, filedialog, messagebox

BG = "#111318"
PANEL = "#1b1e25"
PANEL2 = "#272c36"
FG = "#f2f3f5"
MUTED = "#a3a8b3"
EMBER = "#ff7a32"
HOME = pathlib.Path.home()

class AppHub:
    def __init__(self):
        self.root = tk.Tk()
        self.root.title("OpenComp App Hub")
        self.root.geometry("900x740")
        self.root.minsize(700, 610)
        self.root.configure(bg=BG)
        self.configure_style()
        outer = ttk.Frame(self.root, padding=26)
        outer.pack(fill="both", expand=True)
        ttk.Label(outer, text="OPENCOMP  /  APP HUB", foreground=EMBER,
                  font=("Sans", 9, "bold")).pack(anchor="w")
        ttk.Label(outer, text="Your apps. One desktop.", style="Hero.TLabel").pack(anchor="w", pady=(8, 3))
        ttk.Label(outer, text="Open an installer or application. OpenComp picks the available runtime.",
                  style="Muted.TLabel").pack(anchor="w", pady=(0, 18))
        actions = ttk.Frame(outer)
        actions.pack(fill="x", pady=(0, 16))
        ttk.Button(actions, text="Choose an app file…", style="Accent.TButton",
                   command=self.choose_file).pack(side="left")
        ttk.Button(actions, text="Open Linux app store", command=lambda: self.open_url("https://flathub.org")).pack(side="left", padx=8)
        ttk.Button(actions, text="Refresh status", command=self.refresh_status).pack(side="right")
        self.status_frame = ttk.Frame(outer)
        self.status_frame.pack(fill="x", pady=(0, 15))
        self.cards = {}
        self.make_runtime_cards()
        ttk.Label(outer, text="SUPPORTED FILES", foreground=EMBER,
                  font=("Sans", 9, "bold")).pack(anchor="w", pady=(14, 7))
        supported = ttk.Frame(outer, style="Panel.TFrame", padding=15)
        supported.pack(fill="x")
        ttk.Label(supported, text="Windows  .exe  .msi     •     Android  .apk\nLinux  .flatpakref  .AppImage     •     macOS  experimental preview only",
                  background=PANEL, foreground=FG, justify="left").pack(anchor="w")
        ttk.Label(outer, text="Only open installers from sources you trust. Compatibility varies by app and hardware.",
                  style="Muted.TLabel", wraplength=820).pack(anchor="w", pady=(14, 0))
        self.refresh_status()

    def configure_style(self):
        style = ttk.Style(self.root)
        style.theme_use("clam")
        style.configure(".", background=BG, foreground=FG, fieldbackground=PANEL, bordercolor=PANEL2)
        style.configure("TFrame", background=BG)
        style.configure("Panel.TFrame", background=PANEL)
        style.configure("TLabel", background=BG, foreground=FG)
        style.configure("Muted.TLabel", background=BG, foreground=MUTED)
        style.configure("Hero.TLabel", background=BG, foreground=FG, font=("Sans", 26, "bold"))
        style.configure("TButton", background=PANEL2, foreground=FG, padding=(12, 9), borderwidth=0)
        style.map("TButton", background=[("active", "#3a414e")])
        style.configure("Accent.TButton", background=EMBER, foreground="#171717",
                        font=("Sans", 10, "bold"), padding=(14, 10))
        style.map("Accent.TButton", background=[("active", "#ff965e")])

    def make_runtime_cards(self):
        runtimes = [
            ("Windows", "Wine", "Run many Windows .exe and .msi installers in their own compatibility prefix.", ["wine"]),
            ("Android", "Waydroid", "Run Android apps in desktop windows when Waydroid is installed and initialized.", ["waydroid"]),
            ("Linux", "Flatpak", "Install portable Linux apps from a .flatpakref file or browse Flathub.", ["flatpak"]),
            ("macOS", "Darling", "Experimental compatibility for a limited subset of macOS software. Not a full macOS desktop.", ["darling"]),
        ]
        for name, runtime, description, commands in runtimes:
            card = ttk.Frame(self.status_frame, style="Panel.TFrame", padding=13)
            card.pack(fill="x", pady=4)
            left = ttk.Frame(card, style="Panel.TFrame")
            left.pack(side="left", fill="x", expand=True)
            ttk.Label(left, text=f"{name}  ·  {runtime}", background=PANEL,
                      font=("Sans", 12, "bold")).pack(anchor="w")
            ttk.Label(left, text=description, background=PANEL, foreground=MUTED,
                      wraplength=610, justify="left").pack(anchor="w", pady=(4, 0))
            state = ttk.Label(card, text="Checking…", background=PANEL, foreground=MUTED,
                              font=("Sans", 9, "bold"))
            state.pack(side="right", padx=10)
            self.cards[name] = (state, commands)

    def refresh_status(self):
        for name, (label, commands) in self.cards.items():
            ready = all(shutil.which(command) for command in commands)
            label.configure(text="READY" if ready else "NOT INSTALLED",
                             foreground="#8bd49c" if ready else MUTED)
    
    def open_url(self, url):
        if shutil.which("xdg-open"):
            subprocess.Popen(["xdg-open", url], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        else:
            messagebox.showinfo("OpenComp", url)

    def choose_file(self):
        path = filedialog.askopenfilename(
            title="Choose an application or installer",
            filetypes=[
                ("Supported applications", "*.exe *.msi *.apk *.flatpakref *.AppImage *.appimage *.dmg"),
                ("All files", "*"),
            ])
        if path:
            self.handle_file(path)

    def terminal(self, command):
        if shutil.which("foot"):
            subprocess.Popen(["foot", "-e", *command], start_new_session=True)
        else:
            messagebox.showerror("Terminal unavailable", "OpenComp could not find Foot, the system terminal.")

    def handle_file(self, raw_path):
        path = pathlib.Path(raw_path).expanduser().resolve()
        if not path.is_file():
            messagebox.showerror("App Hub", "That file could not be found.")
            return
        suffix = path.suffix.lower()
        if suffix in (".exe", ".msi"):
            if not shutil.which("wine"):
                messagebox.showwarning("Wine is not installed", "Install Wine from OpenComp Software Store, then try again.")
                return
            action = "install" if suffix == ".msi" else "run or install"
            if not messagebox.askyesno("Run Windows application",
                    f"Use Wine to {action} this file?\n\n{path.name}\n\nOnly continue if you trust its source."):
                return
            command = ["wine", "msiexec", "/i", str(path)] if suffix == ".msi" else ["wine", str(path)]
            self.start_app(command, "Windows application")
        elif suffix == ".apk":
            if not shutil.which("waydroid"):
                messagebox.showinfo("Waydroid is not installed",
                    "Android app support uses Waydroid. It is an optional component and must be installed for your system first. See the official setup guide?")
                if messagebox.askyesno("Waydroid documentation", "Open the official Waydroid installation guide?"):
                    self.open_url("https://docs.waydro.id/usage/install-on-desktops")
                return
            if not messagebox.askyesno("Install Android app",
                    f"Send this APK to Waydroid?\n\n{path.name}\n\nOnly install apps from sources you trust."):
                return
            self.start_app(["waydroid", "app", "install", str(path)], "Android app installation")
        elif suffix == ".flatpakref":
            if not shutil.which("flatpak"):
                messagebox.showwarning("Flatpak is not installed", "Install Flatpak from OpenComp Software Store first.")
                return
            if not messagebox.askyesno("Install Linux app",
                    f"Install this Flatpak reference for your user?\n\n{path.name}\n\nReview the publisher and permissions before proceeding."):
                return
            self.terminal(["flatpak", "install", "--user", "--from", str(path)])
        elif suffix in (".appimage",):
            if not messagebox.askyesno("Run AppImage",
                    f"Make this AppImage executable and launch it?\n\n{path.name}\n\nOnly continue if you trust its source."):
                return
            try:
                path.chmod(path.stat().st_mode | stat.S_IXUSR)
                subprocess.Popen([str(path)], cwd=str(path.parent), start_new_session=True)
            except Exception as exc:
                messagebox.showerror("Could not launch AppImage", str(exc))
        elif suffix == ".dmg":
            messagebox.showinfo("macOS app support",
                "DMG and .app support is experimental. OpenComp does not yet provide a reliable one-click macOS app installer. Darling supports only a subset of macOS software and is not a full macOS environment.")
        else:
            messagebox.showinfo("Unsupported file", f"OpenComp App Hub does not yet install {suffix or 'this file type'} directly.")

    def start_app(self, command, label):
        try:
            subprocess.Popen(command, start_new_session=True)
            messagebox.showinfo(label, "The application was handed to its compatibility runtime. First launches may take a little longer.")
        except Exception as exc:
            messagebox.showerror("Could not launch application", str(exc))

    def open_wine_settings(self):
        if shutil.which("winecfg"):
            self.start_app(["winecfg"], "Wine settings")
        else:
            messagebox.showinfo("Wine settings", "Install Wine first.")

    def open_waydroid(self):
        if not shutil.which("waydroid"):
            self.open_url("https://docs.waydro.id/usage/install-on-desktops")
            return
        if not messagebox.askyesno("Start Android", "Start the Waydroid container and open its Android interface?"):
            return
        if shutil.which("pkexec") and shutil.which("foot"):
            init = "pkexec waydroid init && " if not pathlib.Path("/var/lib/waydroid/images/system.img").exists() else ""
            command = init + "pkexec systemctl enable --now waydroid-container && (waydroid session start >/tmp/opencomp-waydroid-session.log 2>&1 &) && sleep 3 && waydroid show-full-ui"
            subprocess.Popen(["foot", "-e", "sh", "-lc", command], start_new_session=True)
        else:
            messagebox.showerror("Authorization unavailable", "Foot and pkexec are required to initialize and start the Waydroid system service.")

    def run(self):
        controls = ttk.Frame(self.root, padding=(26, 0, 26, 20))
        controls.pack(fill="x")
        ttk.Button(controls, text="Wine settings", command=self.open_wine_settings).pack(side="left")
        ttk.Button(controls, text="Open Android", command=self.open_waydroid).pack(side="left", padx=8)
        ttk.Button(controls, text="Full Windows VM tools", command=self.windows_vm_info).pack(side="left")
        self.root.mainloop()

    def windows_vm_info(self):
        ready = shutil.which("virt-manager") and shutil.which("qemu-system-x86_64")
        if ready:
            subprocess.Popen(["virt-manager"], start_new_session=True)
            return
        messagebox.showinfo("Full Windows environment",
            "For applications that require a complete Windows environment, OpenComp can use an optional QEMU/KVM virtual machine. This is separate from Wine and needs hardware virtualization, extra disk space, a Windows installer and a valid Windows licence. The VM is not yet integrated as individual desktop app windows. Install the optional virtualization tools from Software Store, then open Virtual Machine Manager.")

if __name__ == "__main__":
    hub = AppHub()
    if len(sys.argv) >= 3 and sys.argv[1] == "--open":
        hub.root.withdraw()
        hub.handle_file(sys.argv[2])
        hub.root.destroy()
    else:
        hub.run()
