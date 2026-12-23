"""P06 native shell check. Uses a temporary database, never the user's store."""
from contextlib import closing, contextmanager
import ctypes
from datetime import datetime, timezone
import json
import os
from pathlib import Path
import sqlite3
import subprocess
import tempfile
import time

import win32gui
import win32process

from windows_smoke import RELEASE, read, screenshot

user = ctypes.windll.user32


def key_available():
    # Probe without synthesizing any keystrokes.
    if not user.RegisterHotKey(None, 9012, 3, ord("T")):
        return False
    assert user.UnregisterHotKey(None, 9012)
    return True


@contextmanager
def desktop(folder):
    info = subprocess.STARTUPINFO()
    info.dwFlags = subprocess.STARTF_USESHOWWINDOW
    info.wShowWindow = 4  # SW_SHOWNOACTIVATE
    proc = subprocess.Popen([str(RELEASE / "agenda.exe")], cwd=RELEASE,
                            env=dict(os.environ, AGENDA_DATA_DIR=str(folder)),
                            startupinfo=info)
    matches = []

    def collect(hwnd, _):
        if (win32process.GetWindowThreadProcessId(hwnd)[1] == proc.pid
                and win32gui.GetWindowText(hwnd) == "Agenda"):
            matches.append(hwnd)
        return True

    try:
        for _ in range(100):
            win32gui.EnumWindows(collect, None)
            if matches:
                break
            assert proc.poll() is None
            time.sleep(0.1)
        assert matches, "Missing test window"
        time.sleep(2.5)
        yield matches[0]
    finally:
        for _ in range(2):
            if matches and proc.poll() is None and win32gui.IsWindow(matches[0]):
                win32gui.PostMessage(matches[0], 0x10, 0, 0)
                time.sleep(0.6)
        try:
            proc.wait(timeout=5)
        except subprocess.TimeoutExpired:
            proc.kill()
            proc.wait()
            raise


def run(folder):
    db = folder / "agenda.sqlite"
    free = key_available()
    with desktop(folder):
        assert db.is_file()
        if free:
            assert not key_available(), "Ctrl+Alt+T was not registered"
    if free:
        assert key_available(), "Ctrl+Alt+T not released"
        print("PASS: Ctrl+Alt+T registered and released")
    else:
        print("SKIP: Ctrl+Alt+T already in use")
    while datetime.now(timezone.utc).second >= 50:
        time.sleep(0.5)
    now = datetime.now(timezone.utc)
    config = dict(enabled=True, clock="09:00", capacity=270, advance=0,
                  key="", disabled=[], overrides={})
    with closing(sqlite3.connect(db)) as conn:
        conn.execute("INSERT INTO routines (id, created_us, updated_us, version, "
                     "modified_by, deleted, payload) VALUES ('routine',1,1,1,'test',0,?)",
                     (json.dumps(config),))
        conn.execute("INSERT INTO tasks (id, created_us, updated_us, version, "
                     "modified_by, list_id, title, due, due_time, zone) "
                     "SELECT 'test',1,1,1,'test',id,'Agenda 通知测试',?,?,'UTC' "
                     "FROM task_lists WHERE system_key='inbox'",
                     (now.strftime("%Y-%m-%d"), now.strftime("%H:%M")))
        conn.commit()
    with desktop(folder) as window:
        assert key_available() == free
        assert read(db)["alarm_marks"][0][0] == "due:test"
        screenshot(window, "native-alert")
        win32gui.PostMessage(window, 0x10, 0, 0)
        time.sleep(0.7)
        assert win32gui.IsWindow(window) and not win32gui.IsWindowVisible(window)
        # Exercise tray click handling. Only the real NIN_BALLOONSHOW
        # callback can populate the system display time in this dialog.
        win32gui.PostMessage(window, 0x8000 + 31, 1, 0x405)
        time.sleep(1)
        assert win32gui.IsWindowVisible(window)
        screenshot(window, "native-center")
        print("PASS: notification recorded, tray hide/restore. Inspect native-center for Windows acknowledgement.")


if __name__ == "__main__":
    user.SetProcessDPIAware()
    with tempfile.TemporaryDirectory(prefix="agenda-p06-") as tmp:
        run(Path(tmp))
