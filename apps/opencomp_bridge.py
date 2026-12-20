#!/usr/bin/env python3
"""OpenComp Bridge: discover and manage cross-platform application runtimes."""
import pathlib, shutil, subprocess, tkinter as tk
from tkinter import ttk, messagebox

BG="#111318"; PANEL="#1b1e25"; FG="#f2f3f5"; MUTED="#a3a8b3"; EMBER="#ff7a32"
RUNTIMES = [
    ("Windows", "Wine runs many Windows desktop programs. Bottles provides isolated, manageable app environments.", ["wine", "wineboot"], "wine"),
    ("Android", "Waydroid runs an Android system in a container on supported Linux hardware and kernels.", ["waydroid"], "waydroid"),
    ("macOS", "Darling can run a limited subset of macOS command-line and GUI software. It is experimental and is not a full macOS environment.", ["darling"], "darling"),
    ("Linux", "Native Linux applications run directly. Flatpak adds a convenient source for desktop apps.", ["flatpak"], "flatpak"),
]
class Bridge:
    def __init__(self):
        self.root=tk.Tk(); self.root.title("OpenComp Bridge"); self.root.geometry("820x690"); self.root.minsize(680,560); self.root.configure(bg=BG)
        s=ttk.Style(self.root); s.theme_use("clam"); s.configure(".",background=BG,foreground=FG,fieldbackground=PANEL,bordercolor=PANEL)
        s.configure("TFrame",background=BG); s.configure("Panel.TFrame",background=PANEL)
        s.configure("TLabel",background=BG,foreground=FG); s.configure("Muted.TLabel",background=BG,foreground=MUTED)
        s.configure("Hero.TLabel",background=BG,foreground=FG,font=("Sans",25,"bold"))
        s.configure("TButton",background="#292e38",foreground=FG,padding=(12,8),borderwidth=0)
        s.map("TButton",background=[("active","#3a414e")])
        s.configure("Accent.TButton",background=EMBER,foreground="#171717",font=("Sans",10,"bold"),padding=(13,9))
        outer=ttk.Frame(self.root,padding=24); outer.pack(fill="both",expand=True)
        ttk.Label(outer,text="OPENCOMP  /  BRIDGE",foreground=EMBER,font=("Sans",9,"bold")).pack(anchor="w")
        ttk.Label(outer,text="Run apps from other platforms",style="Hero.TLabel").pack(anchor="w",pady=(8,3))
        ttk.Label(outer,text="Compatibility layers and containers, managed from one place.",style="Muted.TLabel").pack(anchor="w",pady=(0,16))
        self.body=ttk.Frame(outer); self.body.pack(fill="both",expand=True)
        for name,desc,bins,kind in RUNTIMES:
            card=ttk.Frame(self.body,style="Panel.TFrame",padding=15); card.pack(fill="x",pady=5)
            installed=all(shutil.which(x) for x in bins)
            ttk.Label(card,text=name,background=PANEL,font=("Sans",14,"bold")).grid(row=0,column=0,sticky="w")
            ttk.Label(card,text=("Available" if installed else "Not detected"),background=PANEL,foreground=("#8bd49c" if installed else MUTED)).grid(row=0,column=1,sticky="e",padx=8)
            ttk.Label(card,text=desc,background=PANEL,foreground=MUTED,wraplength=610,justify="left").grid(row=1,column=0,columnspan=2,sticky="w",pady=(5,9))
            action=("Open runtime help" if kind in ("darling","waydroid") else "Install runtime")
            ttk.Button(card,text=action,style=("Accent.TButton" if not installed else "TButton"),command=lambda k=kind:self.action(k)).grid(row=0,column=2,rowspan=2,sticky="e",padx=(8,0))
            card.columnconfigure(0,weight=1)
        ttk.Label(outer,text="Compatibility varies by application. Some apps need specific drivers, libraries, or services.",style="Muted.TLabel",wraplength=740).pack(anchor="w",pady=(12,0))
        ttk.Label(outer,text="macOS software is not universally supported. Running a full macOS VM is subject to Apple's hardware and software licence terms.",style="Muted.TLabel",wraplength=740).pack(anchor="w",pady=(5,0))
    def action(self,kind):
        if kind=="wine":
            if not shutil.which("pkexec"): return messagebox.showerror("Authorization unavailable","pkexec is required to install system packages.")
            if messagebox.askyesno("Install Windows compatibility","Install Wine and Winetricks from the configured Arch repositories?"):
                subprocess.Popen(["pkexec","pacman","-S","--needed","wine","winetricks"])
        elif kind=="flatpak":
            if not shutil.which("flatpak"):
                if shutil.which("pkexec") and messagebox.askyesno("Install Flatpak","Install Flatpak from the configured Arch repositories?"):
                    subprocess.Popen(["pkexec","pacman","-S","--needed","flatpak"])
            else:
                messagebox.showinfo("Linux apps","Flatpak is installed. Use OpenComp Software Store or the Flathub website to find applications.")
        elif kind=="waydroid":
            messagebox.showinfo("Android runtime","Waydroid availability depends on kernel binder support and packaging for your system. Install the Waydroid package from a trusted source, then follow the official Waydroid initialization and session setup instructions. This build does not silently install third-party packages.")
        elif kind=="darling":
            messagebox.showinfo("macOS compatibility","Darling is experimental and supports only a subset of macOS software. It is not a macOS desktop or a universal .app launcher. Full macOS virtualization is restricted by Apple's licence to Apple-branded hardware.")
    def run(self): self.root.mainloop()
if __name__=="__main__": Bridge().run()
