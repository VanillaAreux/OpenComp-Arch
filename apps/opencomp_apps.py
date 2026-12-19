#!/usr/bin/env python3
"""Original, lightweight OpenComp desktop applications."""
import os, pathlib, shutil, subprocess, sys, threading, tkinter as tk
from tkinter import ttk, messagebox

BG="#111318"; PANEL="#1b1e25"; PANEL2="#272c36"; FG="#f2f3f5"; MUTED="#a3a8b3"; EMBER="#ff7a32"
HOME=pathlib.Path.home()
def launch(*args):
    try: subprocess.Popen(args, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)
    except Exception as exc: messagebox.showerror("OpenComp",str(exc))
class UI:
    def __init__(self,title,sub,size="850x620"):
        self.root=tk.Tk(); self.root.title(title); self.root.geometry(size); self.root.minsize(650,460); self.root.configure(bg=BG)
        s=ttk.Style(self.root); s.theme_use("clam")
        s.configure(".",background=BG,foreground=FG,fieldbackground=PANEL,bordercolor=PANEL2)
        s.configure("TFrame",background=BG); s.configure("Panel.TFrame",background=PANEL)
        s.configure("TLabel",background=BG,foreground=FG); s.configure("Muted.TLabel",background=BG,foreground=MUTED)
        s.configure("Hero.TLabel",background=BG,foreground=FG,font=("Sans",25,"bold"))
        s.configure("TButton",background=PANEL2,foreground=FG,padding=(13,9),borderwidth=0)
        s.map("TButton",background=[("active","#39404d")])
        s.configure("Accent.TButton",background=EMBER,foreground="#171717",font=("Sans",10,"bold"),padding=(14,10))
        s.map("Accent.TButton",background=[("active","#ff965e")])
        s.configure("TEntry",fieldbackground=PANEL,foreground=FG,insertcolor=FG,padding=9)
        s.configure("Treeview",background=PANEL,fieldbackground=PANEL,foreground=FG,rowheight=29)
        s.configure("Treeview.Heading",background=PANEL2,foreground=FG)
        outer=ttk.Frame(self.root,padding=26); outer.pack(fill="both",expand=True)
        ttk.Label(outer,text="OPENCOMP  /  EMBER",foreground=EMBER,font=("Sans",9,"bold")).pack(anchor="w")
        ttk.Label(outer,text=title,style="Hero.TLabel").pack(anchor="w",pady=(8,2))
        ttk.Label(outer,text=sub,style="Muted.TLabel").pack(anchor="w",pady=(0,20))
        self.body=ttk.Frame(outer); self.body.pack(fill="both",expand=True)
        ttk.Label(outer,text="OpenComp Arch  •  Open. Modular. Yours.",style="Muted.TLabel").pack(anchor="w",pady=(14,0))
    def run(self): self.root.mainloop()
def button(parent,title,desc,fn,c,r):
    f=ttk.Frame(parent,style="Panel.TFrame",padding=15); f.grid(column=c,row=r,sticky="nsew",padx=6,pady=6)
    ttk.Label(f,text=title,background=PANEL,font=("Sans",13,"bold")).pack(anchor="w")
    ttk.Label(f,text=desc,background=PANEL,foreground=MUTED,wraplength=220,justify="left").pack(anchor="w",pady=(6,13))
    ttk.Button(f,text="Open  →",style="Accent.TButton",command=fn).pack(anchor="w")
def home():
    u=UI("Your desktop, in one place","A focused starting point for your OpenComp system.")
    for i in range(3): u.body.columnconfigure(i,weight=1)
    entries=[("Settings","Appearance and connected devices",lambda:launch("opencomp-app","settings")),("Software Store","Find software in Arch repositories",lambda:launch("opencomp-app","store")),("System Monitor","Processor, memory and storage",lambda:launch("opencomp-app","monitor")),("Notes","Local Markdown notes",lambda:launch("opencomp-app","notes")),("Files","Browse folders and files",lambda:launch("dolphin")),("Web","Browse the web",lambda:launch("firefox"))]
    for i,e in enumerate(entries): button(u.body,*e,i%3,i//3)
    u.run()
def settings():
    u=UI("Settings","A small control room for your OpenComp desktop.")
    ttk.Label(u.body,text="Appearance",font=("Sans",14,"bold")).pack(anchor="w")
    dark=tk.BooleanVar(value=True); ttk.Checkbutton(u.body,text="Prefer dark appearance in GTK applications",variable=dark).pack(anchor="w",pady=12)
    def apply():
        val="1" if dark.get() else "0"
        for ver in ("gtk-3.0","gtk-4.0"):
            p=HOME/".config"/ver/"settings.ini"; p.parent.mkdir(parents=True,exist_ok=True)
            p.write_text("[Settings]\ngtk-application-prefer-dark-theme="+val+"\n")
        messagebox.showinfo("OpenComp Settings","Appearance preference saved. Reopen applications to apply it.")
    ttk.Button(u.body,text="Apply appearance",style="Accent.TButton",command=apply).pack(anchor="w",pady=(0,24))
    ttk.Label(u.body,text="Connected devices",font=("Sans",14,"bold")).pack(anchor="w",pady=(0,8))
    row=ttk.Frame(u.body); row.pack(anchor="w")
    for title,cmd in [("Network","nm-connection-editor"),("Bluetooth","blueman-manager"),("Audio","pavucontrol"),("Module Manager","opencomp-ocm-manager"),("Driver Assistant","opencomp-driver-assistant")]:
        if shutil.which(cmd): ttk.Button(row,text=title,command=lambda c=cmd:launch(c)).pack(side="left",padx=(0,7))
    u.run()
def notes():
    folder=HOME/"Documents"/"OpenComp Notes"; folder.mkdir(parents=True,exist_ok=True); path=folder/"Quick note.md"
    u=UI("Notes","Your notes are saved locally in Documents / OpenComp Notes.","850x650")
    bar=ttk.Frame(u.body); bar.pack(fill="x",pady=(0,10)); name=tk.StringVar(value=path.name)
    ttk.Entry(bar,textvariable=name,width=34).pack(side="left",padx=(0,8))
    text=tk.Text(u.body,bg=PANEL,fg=FG,insertbackground=FG,relief="flat",padx=15,pady=13,wrap="word",undo=True,font=("Sans",11)); text.pack(fill="both",expand=True)
    if path.exists(): text.insert("1.0",path.read_text(errors="replace"))
    def save():
        filename=pathlib.Path(name.get()).name.strip()
        if not filename: messagebox.showwarning("Notes","Enter a filename."); return
        if not filename.endswith(".md"): filename+=".md"
        target=folder/filename; target.write_text(text.get("1.0","end-1c"))
        messagebox.showinfo("Saved",f"Saved {target}")
    ttk.Button(bar,text="Save note",style="Accent.TButton",command=save).pack(side="left")
    u.run()
def monitor():
    u=UI("System Monitor","A lightweight snapshot of this computer.")
    values={}
    for key,title in [("cpu","Processor load"),("mem","Memory"),("disk","Root storage"),("up","Uptime")]:
        f=ttk.Frame(u.body,style="Panel.TFrame",padding=16); f.pack(fill="x",pady=5)
        ttk.Label(f,text=title,background=PANEL,foreground=MUTED).pack(anchor="w")
        values[key]=ttk.Label(f,text="Reading…",background=PANEL,font=("Sans",16,"bold")); values[key].pack(anchor="w",pady=(5,0))
    def refresh():
        try: values["cpu"].configure(text=" / ".join(f"{x:.2f}" for x in os.getloadavg())+"  (1 / 5 / 15 min)")
        except OSError: values["cpu"].configure(text="Unavailable")
        try:
            d={k:int(v.strip().split()[0]) for k,v in (line.split(":",1) for line in pathlib.Path("/proc/meminfo").read_text().splitlines())}
            used=d["MemTotal"]-d.get("MemAvailable",d["MemFree"]); values["mem"].configure(text=f"{used/1048576:.1f} GiB used / {d['MemTotal']/1048576:.1f} GiB total ({used/d['MemTotal']*100:.0f}%)")
        except Exception: values["mem"].configure(text="Unavailable")
        x=shutil.disk_usage("/"); values["disk"].configure(text=f"{x.used/x.total*100:.0f}% used  •  {x.free/1e9:.1f} GB free")
        try:
            sec=int(float(pathlib.Path("/proc/uptime").read_text().split()[0])); values["up"].configure(text=f"{sec//86400} days, {(sec%86400)//3600} hours, {(sec%3600)//60} minutes")
        except Exception: values["up"].configure(text="Unavailable")
    ttk.Button(u.body,text="Refresh readings",style="Accent.TButton",command=refresh).pack(anchor="w",pady=8); refresh(); u.run()
def store():
    u=UI("Software Store","Search configured Arch repositories. Installation requires system authorization.","900x650")
    bar=ttk.Frame(u.body); bar.pack(fill="x",pady=(0,10)); q=tk.StringVar(); entry=ttk.Entry(bar,textvariable=q); entry.pack(side="left",fill="x",expand=True,padx=(0,8))
    tree=ttk.Treeview(u.body,columns=("pkg","ver","desc"),show="headings")
    for c,t,w in [("pkg","Package",180),("ver","Version",140),("desc","Description",450)]: tree.heading(c,text=t); tree.column(c,width=w,anchor="w")
    tree.pack(fill="both",expand=True); status=tk.StringVar(value="Search for an application or package."); ttk.Label(u.body,textvariable=status,style="Muted.TLabel").pack(anchor="w",pady=8)
    found={}
    def search():
        term=q.get().strip()
        if not term:return
        status.set("Searching repositories…"); tree.delete(*tree.get_children()); found.clear()
        def worker():
            try:
                p=subprocess.run(["pacman","-Ss",term],capture_output=True,text=True,timeout=35); lines=p.stdout.splitlines(); rows=[]
                for i in range(0,len(lines)-1,2):
                    h=lines[i].strip(); d=lines[i+1].strip()
                    if "/" not in h:continue
                    rest=h.split("/",1)[1].split()
                    if rest: rows.append((rest[0],rest[1] if len(rest)>1 else "",d))
                def show():
                    for pkg,ver,desc in rows[:100]:
                        iid=tree.insert("","end",values=(pkg,ver,desc)); found[iid]=pkg
                    status.set(f"{len(rows)} result(s). Select a package to install.")
                u.root.after(0,show)
            except Exception as e: u.root.after(0,lambda err=e:status.set(f"Search failed: {err}"))
        threading.Thread(target=worker,daemon=True).start()
    def install():
        sel=tree.selection()
        if not sel:messagebox.showinfo("Software Store","Select a package first.");return
        pkg=found[sel[0]]
        if not messagebox.askyesno("Install software",f"Install {pkg} from your configured repositories?"):return
        if not shutil.which("pkexec"):messagebox.showerror("Authorization unavailable","pkexec is required for authorized installs.");return
        launch("foot","-e","pkexec","pacman","-S","--needed","--noconfirm",pkg); status.set(f"Install request started for {pkg}. Follow the authorization prompt.")
    ttk.Button(bar,text="Search",style="Accent.TButton",command=search).pack(side="left")
    ttk.Button(u.body,text="Install selected",command=install).pack(anchor="w",pady=8); entry.bind("<Return>",lambda _e:search()); u.run()
def main():
    name=sys.argv[1] if len(sys.argv)>1 else "home"
    apps={"home":home,"settings":settings,"notes":notes,"monitor":monitor,"store":store}
    if name not in apps: raise SystemExit("Usage: opencomp-app {home|settings|store|monitor|notes}")
    apps[name]()
if __name__=="__main__": main()
