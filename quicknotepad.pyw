#!/usr/bin/env python3
# Versión Windows sin consola — mismo código que quicknotepad.py
# Ejecuta con doble clic o añade al inicio de Windows.

import tkinter as tk
import os

try:
    from pynput import keyboard as pynput_keyboard
    PYNPUT_OK = True
except ImportError:
    PYNPUT_OK = False


NOTES_FILE = os.path.join(os.path.expanduser("~"), ".quicknotepad.txt")
WIN_W, WIN_H = 620, 420
BG_DARK   = "#1e1e1e"
BG_BAR    = "#2d2d2d"
BG_BTN    = "#3a3a3a"
FG_MAIN   = "#e0e0e0"
FG_DIM    = "#6a6a6a"
FG_ACCENT = "#569cd6"
SEL_BG    = "#264f78"


class QuickNotepad:
    def __init__(self):
        self.root = tk.Tk()
        self.root.title("Quick Notepad")
        self.root.configure(bg=BG_DARK)
        self.root.attributes("-topmost", True)
        self._center_window()
        self._build_ui()
        self._load_notes()
        self.root.protocol("WM_DELETE_WINDOW", self._hide)
        self.root.bind("<Escape>", lambda _: self._hide())
        self.text.bind("<<Modified>>", self._on_change)
        if PYNPUT_OK:
            self._start_hotkey_listener()
        else:
            self._set_status("Instala pynput para usar Alt+Espacio:  pip install pynput")

    def _center_window(self):
        self.root.update_idletasks()
        sw = self.root.winfo_screenwidth()
        sh = self.root.winfo_screenheight()
        x = (sw - WIN_W) // 2
        y = (sh - WIN_H) // 2
        self.root.geometry(f"{WIN_W}x{WIN_H}+{x}+{y}")

    def _build_ui(self):
        bar = tk.Frame(self.root, bg=BG_BAR, height=38)
        bar.pack(fill=tk.X)
        bar.pack_propagate(False)

        tk.Label(bar, text="  Quick Notepad",
                 bg=BG_BAR, fg=FG_ACCENT,
                 font=("Segoe UI", 10, "bold")).pack(side=tk.LEFT)

        tk.Label(bar, text="Alt+Espacio  →  mostrar / ocultar",
                 bg=BG_BAR, fg=FG_DIM,
                 font=("Segoe UI", 8)).pack(side=tk.LEFT, padx=8)

        for label, cmd in [("Copiar todo", self._copy_all), ("Limpiar", self._clear)]:
            tk.Button(bar, text=label, command=cmd,
                      bg=BG_BTN, fg=FG_MAIN,
                      activebackground="#505050", activeforeground=FG_MAIN,
                      relief=tk.FLAT, font=("Segoe UI", 8),
                      padx=10, pady=5, cursor="hand2", bd=0
                      ).pack(side=tk.RIGHT, padx=3, pady=4)

        frame = tk.Frame(self.root, bg=BG_DARK)
        frame.pack(fill=tk.BOTH, expand=True, padx=2, pady=(0, 2))

        sb = tk.Scrollbar(frame, bg=BG_BAR, troughcolor=BG_DARK,
                          width=10, relief=tk.FLAT)
        sb.pack(side=tk.RIGHT, fill=tk.Y)

        self.text = tk.Text(
            frame,
            wrap=tk.WORD,
            font=("Consolas", 11),
            bg=BG_DARK, fg=FG_MAIN,
            insertbackground="#ffffff",
            selectbackground=SEL_BG,
            relief=tk.FLAT,
            padx=14, pady=12,
            undo=True,
            yscrollcommand=sb.set,
        )
        self.text.pack(fill=tk.BOTH, expand=True)
        sb.config(command=self.text.yview)

        self._status = tk.StringVar(value="Listo  |  Las notas se guardan automaticamente")
        tk.Label(self.root, textvariable=self._status,
                 bg=BG_BAR, fg=FG_DIM,
                 font=("Segoe UI", 8), anchor=tk.W, padx=10, pady=4
                 ).pack(fill=tk.X)

    def _load_notes(self):
        if os.path.exists(NOTES_FILE):
            try:
                with open(NOTES_FILE, "r", encoding="utf-8") as f:
                    self.text.insert("1.0", f.read())
                self.text.edit_modified(False)
            except Exception:
                pass

    def _save_notes(self):
        try:
            content = self.text.get("1.0", "end-1c")
            with open(NOTES_FILE, "w", encoding="utf-8") as f:
                f.write(content)
            self._set_status("Guardado  ✓", reset=True)
        except Exception as e:
            self._set_status(f"Error al guardar: {e}")

    def _on_change(self, _=None):
        if self.text.edit_modified():
            self._save_notes()
            self.text.edit_modified(False)

    def _copy_all(self):
        content = self.text.get("1.0", "end-1c")
        self.root.clipboard_clear()
        self.root.clipboard_append(content)
        self._set_status("Todo copiado al portapapeles  ✓", reset=True)

    def _clear(self):
        self.text.delete("1.0", tk.END)
        self._save_notes()

    def _set_status(self, msg, reset=False):
        self._status.set(msg)
        if reset:
            self.root.after(2500, lambda: self._status.set("Listo"))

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

    def _start_hotkey_listener(self):
        pressed = set()

        def on_press(key):
            pressed.add(key)
            alt = any(k in pressed for k in (
                pynput_keyboard.Key.alt,
                pynput_keyboard.Key.alt_l,
                pynput_keyboard.Key.alt_r,
            ))
            if alt and key == pynput_keyboard.Key.space:
                self.root.after(0, self._toggle)

        def on_release(key):
            pressed.discard(key)

        listener = pynput_keyboard.Listener(on_press=on_press, on_release=on_release)
        listener.daemon = True
        listener.start()

    def run(self):
        self.root.mainloop()


if __name__ == "__main__":
    app = QuickNotepad()
    app.run()
