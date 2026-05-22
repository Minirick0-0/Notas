#!/usr/bin/env python3
import tkinter as tk
import os
import sys

try:
    from pynput import keyboard as pynput_keyboard
    PYNPUT_OK = True
except ImportError:
    PYNPUT_OK = False

try:
    import winreg
    WINREG_OK = True
except ImportError:
    WINREG_OK = False

NOTES_FILE  = os.path.join(os.path.expanduser("~"), ".quicknotepad.txt")
APP_NAME    = "QuickNotepad"
WIN_W, WIN_H = 460, 300

# ── Paleta minimalist negro / blanco / gris ───────────────────────────────────
BG      = "#0c0c0c"
BG_BAR  = "#131313"
FG      = "#dedede"
FG_DIM  = "#363636"
FG_MID  = "#686868"
SEL_BG  = "#272727"


class QuickNotepad:
    def __init__(self):
        self.root = tk.Tk()
        self.root.title("notas")
        self.root.configure(bg=BG)
        self.root.overrideredirect(True)   # sin barra de título del sistema
        self.root.attributes("-topmost", True)
        self._center_window()
        self._build_ui()
        self._load_notes()
        self.root.bind("<Escape>", lambda _: self._hide())
        self.text.bind("<<Modified>>", self._on_change)
        self.text.bind("<KeyRelease>", self._update_counts)
        self._drag_x = self._drag_y = 0
        for w in (self.bar, self.lbl_title, self.lbl_hint):
            w.bind("<ButtonPress-1>", self._drag_start)
            w.bind("<B1-Motion>",     self._drag_move)
        self._hotkey_fired = False
        if PYNPUT_OK:
            self._start_hotkey_listener()
        else:
            self._set_status("pip install pynput  →  activa Win+Alt")

    def _center_window(self):
        self.root.update_idletasks()
        sw = self.root.winfo_screenwidth()
        sh = self.root.winfo_screenheight()
        x  = (sw - WIN_W) // 2
        y  = (sh - WIN_H) // 2
        self.root.geometry(f"{WIN_W}x{WIN_H}+{x}+{y}")

    def _build_ui(self):
        # ── Barra superior ────────────────────────────────────────────────────
        self.bar = tk.Frame(self.root, bg=BG_BAR, height=30)
        self.bar.pack(fill=tk.X)
        self.bar.pack_propagate(False)

        self.lbl_title = tk.Label(
            self.bar, text="notas",
            bg=BG_BAR, fg=FG_MID,
            font=("Segoe UI", 8, "bold"),
        )
        self.lbl_title.pack(side=tk.LEFT, padx=(12, 0))

        self.lbl_hint = tk.Label(
            self.bar, text="  Win+Alt",
            bg=BG_BAR, fg=FG_DIM,
            font=("Segoe UI", 7),
        )
        self.lbl_hint.pack(side=tk.LEFT)

        # Botón cerrar / ocultar
        tk.Button(
            self.bar, text="×", command=self._hide,
            bg=BG_BAR, fg=FG_MID,
            activebackground=BG_BAR, activeforeground=FG,
            relief=tk.FLAT, font=("Segoe UI", 11),
            cursor="hand2", bd=0, padx=8,
        ).pack(side=tk.RIGHT, padx=(0, 2))

        # Botón inicio automático
        self._startup_var = tk.StringVar(value=self._startup_label())
        tk.Button(
            self.bar, textvariable=self._startup_var,
            command=self._toggle_startup,
            bg=BG_BAR, fg=FG_DIM,
            activebackground=BG_BAR, activeforeground=FG_MID,
            relief=tk.FLAT, font=("Segoe UI", 7),
            cursor="hand2", bd=0, padx=8,
        ).pack(side=tk.RIGHT)

        # Separador de 1 px
        tk.Frame(self.root, bg=FG_DIM, height=1).pack(fill=tk.X)

        # ── Área de texto ─────────────────────────────────────────────────────
        frame = tk.Frame(self.root, bg=BG)
        frame.pack(fill=tk.BOTH, expand=True)

        sb = tk.Scrollbar(
            frame, bg=BG_BAR, troughcolor=BG,
            width=5, relief=tk.FLAT, bd=0,
        )
        sb.pack(side=tk.RIGHT, fill=tk.Y)

        self.text = tk.Text(
            frame,
            wrap=tk.WORD,
            font=("Consolas", 11),
            bg=BG, fg=FG,
            insertbackground=FG,
            selectbackground=SEL_BG,
            selectforeground=FG,
            relief=tk.FLAT,
            padx=14, pady=10,
            undo=True,
            borderwidth=0,
            yscrollcommand=sb.set,
            spacing1=2, spacing3=2,
        )
        self.text.pack(fill=tk.BOTH, expand=True)
        sb.config(command=self.text.yview)

        # ── Barra de estado ───────────────────────────────────────────────────
        sbar = tk.Frame(self.root, bg=BG_BAR, height=20)
        sbar.pack(fill=tk.X)
        sbar.pack_propagate(False)

        self._status_var = tk.StringVar(value="listo")
        tk.Label(
            sbar, textvariable=self._status_var,
            bg=BG_BAR, fg=FG_DIM,
            font=("Segoe UI", 7), anchor=tk.W, padx=10,
        ).pack(side=tk.LEFT, fill=tk.Y)

        self._counts_var = tk.StringVar(value="0w  0c")
        tk.Label(
            sbar, textvariable=self._counts_var,
            bg=BG_BAR, fg=FG_DIM,
            font=("Segoe UI", 7), anchor=tk.E, padx=10,
        ).pack(side=tk.RIGHT, fill=tk.Y)

    # ── Arrastrar ventana (sin barra del sistema) ─────────────────────────────
    def _drag_start(self, e):
        self._drag_x, self._drag_y = e.x, e.y

    def _drag_move(self, e):
        x = self.root.winfo_x() + (e.x - self._drag_x)
        y = self.root.winfo_y() + (e.y - self._drag_y)
        self.root.geometry(f"+{x}+{y}")

    # ── Notas ─────────────────────────────────────────────────────────────────
    def _load_notes(self):
        if os.path.exists(NOTES_FILE):
            try:
                with open(NOTES_FILE, "r", encoding="utf-8") as f:
                    self.text.insert("1.0", f.read())
                self.text.edit_modified(False)
                self._update_counts()
            except Exception:
                pass

    def _save_notes(self):
        try:
            with open(NOTES_FILE, "w", encoding="utf-8") as f:
                f.write(self.text.get("1.0", "end-1c"))
            self._set_status("✓ guardado", reset=True)
        except Exception as e:
            self._set_status(f"error: {e}")

    def _on_change(self, _=None):
        if self.text.edit_modified():
            self._save_notes()
            self.text.edit_modified(False)

    def _update_counts(self, _=None):
        c = self.text.get("1.0", "end-1c")
        words = len(c.split()) if c.strip() else 0
        self._counts_var.set(f"{words}w  {len(c)}c")

    # ── Estado ────────────────────────────────────────────────────────────────
    def _set_status(self, msg, reset=False):
        self._status_var.set(msg)
        if reset:
            self.root.after(2000, lambda: self._status_var.set("listo"))

    # ── Mostrar / ocultar ─────────────────────────────────────────────────────
    def _hide(self):
        self._save_notes()
        self.root.withdraw()

    def _show(self):
        self.root.deiconify()
        self.root.lift()
        self.root.attributes("-topmost", True)
        self.root.focus_force()
        self.text.focus_set()

    def _toggle(self):
        if self.root.state() == "withdrawn":
            self._show()
        else:
            self._hide()

    # ── Inicio automático (registro de Windows) ───────────────────────────────
    def _reg_key(self):
        return winreg.OpenKey(
            winreg.HKEY_CURRENT_USER,
            r"SOFTWARE\Microsoft\Windows\CurrentVersion\Run",
            0, winreg.KEY_ALL_ACCESS,
        )

    def _is_startup(self):
        if not WINREG_OK:
            return False
        try:
            k = self._reg_key()
            winreg.QueryValueEx(k, APP_NAME)
            winreg.CloseKey(k)
            return True
        except OSError:
            return False

    def _startup_label(self):
        return "inicio ✓" if self._is_startup() else "inicio"

    def _toggle_startup(self):
        if not WINREG_OK:
            self._set_status("solo disponible en Windows", reset=True)
            return
        try:
            k = self._reg_key()
            if self._is_startup():
                winreg.DeleteValue(k, APP_NAME)
                self._set_status("eliminado del inicio automático", reset=True)
            else:
                exe    = os.path.join(os.path.dirname(sys.executable), "pythonw.exe")
                script = os.path.abspath(__file__)
                winreg.SetValueEx(k, APP_NAME, 0, winreg.REG_SZ, f'"{exe}" "{script}"')
                self._set_status("✓ se abre al encender el PC", reset=True)
            winreg.CloseKey(k)
            self._startup_var.set(self._startup_label())
        except Exception as e:
            self._set_status(f"error: {e}", reset=True)

    # ── Atajo global Win+Alt ──────────────────────────────────────────────────
    def _start_hotkey_listener(self):
        K        = pynput_keyboard.Key
        pressed  = set()
        WIN_KEYS = {K.cmd, K.cmd_l, K.cmd_r}
        ALT_KEYS = {K.alt, K.alt_l, K.alt_r}

        def on_press(key):
            pressed.add(key)
            win    = bool(pressed & WIN_KEYS)
            alt    = bool(pressed & ALT_KEYS)
            is_win = key in WIN_KEYS
            is_alt = key in ALT_KEYS
            if (win and is_alt) or (alt and is_win):
                if not self._hotkey_fired:
                    self._hotkey_fired = True
                    self.root.after(0, self._toggle)

        def on_release(key):
            pressed.discard(key)
            if not (pressed & WIN_KEYS) and not (pressed & ALT_KEYS):
                self._hotkey_fired = False

        listener = pynput_keyboard.Listener(on_press=on_press, on_release=on_release)
        listener.daemon = True
        listener.start()

    def run(self):
        self.root.mainloop()


if __name__ == "__main__":
    app = QuickNotepad()
    app.run()
