#!/usr/bin/env python3
import json, re, subprocess, sys
from PyQt6.QtCore import QThread, pyqtSignal
from PyQt6.QtWidgets import (QApplication,QMainWindow,QWidget,QVBoxLayout,QHBoxLayout,QLabel,
 QPushButton,QComboBox,QLineEdit,QStackedWidget,QMessageBox,QPlainTextEdit,QRadioButton,
 QButtonGroup,QCheckBox,QProgressBar)

ENGINE="/usr/local/bin/opencomp-install-engine"
class Worker(QThread):
    line=pyqtSignal(str); finished_ok=pyqtSignal(bool)
    def __init__(self,cfg): super().__init__(); self.cfg=cfg
    def run(self):
        try:
            p=subprocess.Popen(["sudo","-n",ENGINE],stdin=subprocess.PIPE,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
            p.stdin.write(json.dumps(self.cfg)); p.stdin.close()
            for s in p.stdout: self.line.emit(s.rstrip())
            self.finished_ok.emit(p.wait()==0)
        except Exception as e: self.line.emit(str(e)); self.finished_ok.emit(False)

class Window(QMainWindow):
    def __init__(self):
        super().__init__(); self.setWindowTitle("OpenComp Installer"); self.resize(880,620)
        self.setStyleSheet("""
        QMainWindow,QWidget{background:#17191d;color:#f3f3f3;font-size:14px}
        QLabel#brand{font-size:30px;font-weight:700;color:#ff8738}
        QLabel#muted{color:#b8bec8} QPushButton{background:#ed7932;color:white;border:0;border-radius:7px;padding:11px 20px;font-weight:600}
        QLineEdit,QComboBox{background:#252932;border:1px solid #454b57;border-radius:6px;padding:9px;color:white}
        QPlainTextEdit{background:#101216;border:1px solid #454b57;border-radius:6px}
        """)
        root=QWidget(); self.setCentralWidget(root); v=QVBoxLayout(root)
        brand=QLabel("OpenComp"); brand.setObjectName("brand"); v.addWidget(brand)
        self.stack=QStackedWidget(); v.addWidget(self.stack,1)
        self.stack.addWidget(self.welcome()); self.stack.addWidget(self.disk_page()); self.stack.addWidget(self.account_page()); self.stack.addWidget(self.review_page()); self.stack.addWidget(self.progress_page())
        nav=QHBoxLayout(); self.back=QPushButton("Back"); self.next=QPushButton("Continue")
        self.back.clicked.connect(self.previous); self.next.clicked.connect(self.advance); nav.addWidget(self.back); nav.addStretch(); nav.addWidget(self.next); v.addLayout(nav)
        self.load_disks(); self.sync_nav()
    def page(self,title,description):
        w=QWidget(); l=QVBoxLayout(w); t=QLabel(title); t.setStyleSheet("font-size:22px;font-weight:650")
        d=QLabel(description); d.setObjectName("muted"); d.setWordWrap(True); l.addWidget(t); l.addWidget(d); return w,l
    def welcome(self):
        w,l=self.page("Welcome to OpenComp","Install the complete OpenComp operating system with a graphical setup. No Archinstall menus or terminal commands.")
        l.addSpacing(16); l.addWidget(QLabel("Connect to the internet before continuing. OpenComp downloads system packages during installation."))
        l.addWidget(QLabel("Windows dual boot: first use Windows Disk Management to shrink the Windows volume. Leave at least 40 GiB as unallocated space. OpenComp will use only that unallocated space and reuse the existing EFI System Partition; it will not resize or format Windows partitions."))
        l.addWidget(QLabel("For BitLocker-protected Windows, save your recovery key and suspend BitLocker protection before changing boot configuration. Keep Secure Boot disabled for this development release."))
        l.addStretch(); return w
    def disk_page(self):
        w,l=self.page("Choose installation type","The installer supports a dedicated drive or free unallocated space alongside Windows.")
        self.along=QRadioButton("Install alongside Windows / existing OS (use unallocated space only)"); self.along.setChecked(True)
        self.erase=QRadioButton("Erase the entire selected drive (deletes all data)")
        self.group=QButtonGroup(self); self.group.addButton(self.along); self.group.addButton(self.erase)
        l.addWidget(self.along); l.addWidget(self.erase); l.addWidget(QLabel("Destination drive")); self.disk=QComboBox(); l.addWidget(self.disk)
        self.diskinfo=QLabel("Drive details"); self.diskinfo.setObjectName("muted"); l.addWidget(self.diskinfo)
        self.disk.currentIndexChanged.connect(self.inspect_disk); l.addStretch(); return w
    def field(self,l,label,secret=False):
        l.addWidget(QLabel(label)); e=QLineEdit(); e.setPlaceholderText(label)
        if secret: e.setEchoMode(QLineEdit.EchoMode.Password)
        l.addWidget(e); return e
    def account_page(self):
        w,l=self.page("Create your account","Choose the login details for your new OpenComp installation.")
        self.username=self.field(l,"Username"); self.hostname=self.field(l,"Computer name")
        self.password=self.field(l,"Password",True); self.confirm=self.field(l,"Confirm password",True)
        l.addWidget(QLabel("Time zone")); self.timezone=QComboBox(); self.timezone.addItems(["America/Chicago","America/New_York","America/Denver","America/Los_Angeles","UTC"]); l.addWidget(self.timezone)
        l.addStretch(); return w
    def review_page(self):
        w,l=self.page("Ready to install","Review carefully. No disk changes happen until you confirm installation.")
        self.review=QLabel(); self.review.setWordWrap(True); l.addWidget(self.review)
        self.ack=QCheckBox("I have backed up important files and understand the disk changes."); l.addWidget(self.ack); l.addStretch(); return w
    def progress_page(self):
        w,l=self.page("Installing OpenComp","Keep the PC connected to power and internet. Do not shut it down.")
        self.progress=QProgressBar(); self.progress.setRange(0,0); self.log=QPlainTextEdit(); self.log.setReadOnly(True)
        l.addWidget(self.progress); l.addWidget(self.log,1); return w
    def load_disks(self):
        self.disk.clear()
        try:
            data=json.loads(subprocess.check_output(["lsblk","-J","-b","-o","NAME,SIZE,MODEL,TYPE,TRAN"],text=True))
            for d in data.get("blockdevices",[]):
                if d.get("type")=="disk" and not d["name"].startswith(("loop","ram")):
                    self.disk.addItem(f"/dev/{d['name']} — {int(d.get('size') or 0)/1024**3:.1f} GB — {d.get('model') or 'Drive'}",f"/dev/{d['name']}")
        except Exception as e: self.diskinfo.setText("Unable to list drives: "+str(e))
        self.inspect_disk()
    def inspect_disk(self):
        path=self.disk.currentData()
        if not path: return
        try:
            out=subprocess.check_output(["lsblk","-o","NAME,SIZE,FSTYPE,PARTLABEL,MOUNTPOINT",path],text=True)
            self.diskinfo.setText(out)
        except Exception as e: self.diskinfo.setText(str(e))
    def sync_nav(self):
        i=self.stack.currentIndex(); self.back.setVisible(0<i<4)
        if i<4: self.next.setText("Install OpenComp" if i==3 else "Continue")
    def previous(self):
        self.stack.setCurrentIndex(max(0,self.stack.currentIndex()-1)); self.sync_nav()
    def advance(self):
        i=self.stack.currentIndex()
        if i==0: self.stack.setCurrentIndex(1)
        elif i==1:
            if not self.disk.currentData(): QMessageBox.warning(self,"No drive","No destination drive detected."); return
            self.stack.setCurrentIndex(2)
        elif i==2:
            u=self.username.text().strip(); h=self.hostname.text().strip(); p=self.password.text()
            if not re.fullmatch(r"[a-z_][a-z0-9_-]{0,31}",u): QMessageBox.warning(self,"Username","Use lowercase letters, numbers, _ or -; begin with a letter."); return
            if not re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9.-]{0,62}",h): QMessageBox.warning(self,"Computer name","Enter a valid computer name."); return
            if len(p)<8 or p!=self.confirm.text() or any(c in p for c in ":\r\n"): QMessageBox.warning(self,"Password","Passwords must match, be at least 8 characters, and contain no colon or newline."); return
            self.mode="erase" if self.erase.isChecked() else "alongside"
            self.review.setText(f"Drive: {self.disk.currentData()}\nMode: {'Erase entire drive' if self.mode=='erase' else 'Use unallocated space; preserve existing partitions'}\nUsername: {u}\nComputer: {h}\nTime zone: {self.timezone.currentText()}\n\nOpenComp will install the base system, KDE Plasma, its applications, drivers and boot menu.")
            self.stack.setCurrentIndex(3)
        elif i==3:
            if not self.ack.isChecked(): QMessageBox.warning(self,"Confirmation required","Confirm that you have backed up important files."); return
            disk=self.disk.currentData()
            if self.mode=="erase":
                ans=QMessageBox.warning(self,"ERASE ENTIRE DRIVE",f"ALL DATA on {disk} will be deleted. This cannot be undone. Continue?",QMessageBox.StandardButton.Yes|QMessageBox.StandardButton.Cancel,QMessageBox.StandardButton.Cancel)
                if ans!=QMessageBox.StandardButton.Yes: return
            cfg={"disk":disk,"mode":self.mode,"confirm_erase":disk if self.mode=="erase" else None,"username":self.username.text().strip(),"hostname":self.hostname.text().strip(),"password":self.password.text(),"timezone":self.timezone.currentText()}
            self.password.clear(); self.confirm.clear(); self.stack.setCurrentIndex(4); self.back.hide(); self.next.setEnabled(False)
            self.worker=Worker(cfg); self.worker.line.connect(self.log.appendPlainText); self.worker.finished_ok.connect(self.complete); self.worker.start()
        self.sync_nav()
    def complete(self,ok):
        self.progress.setRange(0,1); self.progress.setValue(1 if ok else 0)
        self.log.appendPlainText("\nOpenComp installation completed. Remove USB and reboot." if ok else "\nInstallation failed. Do not reboot; review the error log.")
        self.next.setEnabled(True); self.next.setText("Finish" if ok else "Close")
        try: self.next.clicked.disconnect()
        except TypeError: pass
        self.next.clicked.connect(self.close)
        if ok: QMessageBox.information(self,"OpenComp installed","OpenComp is installed. Remove the USB and reboot.")
        else: QMessageBox.critical(self,"Installation failed","Installation did not complete. Review the log before rebooting.")

app=QApplication(sys.argv); win=Window(); win.show(); sys.exit(app.exec())
