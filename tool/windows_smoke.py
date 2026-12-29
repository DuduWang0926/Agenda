"""Windows x64 release acceptance. Run with Python, pywin32 and Pillow."""

import ctypes as c
import os
import json
from datetime import datetime, timezone
from pathlib import Path
import shutil
import sqlite3
import subprocess
import tempfile
import time
import uuid
from contextlib import closing, contextmanager

import win32gui
import win32file
import win32process
import win32ui
from PIL import Image

BUILD = Path(__file__).resolve().parents[1] / "build"
RELEASE = BUILD / "windows/x64/runner/Release"
TITLE = "整理实习材料"
kernel = c.windll.kernel32
advapi = c.windll.advapi32
ptr = c.c_void_p
uint = c.c_uint32


def check(ok):
    if not ok:
        raise c.WinError()


class SecurityCapabilities(c.Structure):
    _fields_ = [("sid", ptr), ("caps", ptr), ("count", uint), ("reserved", uint)]


class StartupInfoEx(c.Structure):
    # Native x64 STARTUPINFOW, followed by the extended attribute list.
    _fields_ = [("cb", uint), ("unused", c.c_byte * 56), ("flags", uint),
                ("show", c.c_ushort), ("padding", c.c_byte * 38), ("attrs", ptr)]


class ProcessInfo(c.Structure):
    _fields_ = [("process", ptr), ("thread", ptr), ("pid", uint), ("tid", uint)]


@contextmanager
def assets_drive(folder):
    # Flutter opens assets as drive-root relative paths when AppContainer
    # denies GetFinalPathNameByHandle. Map only the bundled assets for startup.
    drive = next(f"{letter}:" for letter in "ZYXWVUTSRQPONMLKJIHG"
                 if not kernel.GetLogicalDrives() & (1 << (ord(letter)-65)))
    target = "\\??\\" + str(folder)
    win32file.DefineDosDevice(9, drive, target)
    try:
        yield drive + "\\"
    finally:
        win32file.DefineDosDevice(15, drive, target)


def launch(exe, sid, root):
    size = c.c_size_t()
    kernel.InitializeProcThreadAttributeList(None, 1, 0, c.byref(size))
    attrs = c.create_string_buffer(size.value)
    check(kernel.InitializeProcThreadAttributeList(attrs, 1, 0, c.byref(size)))
    try:
        security = SecurityCapabilities(sid, None, 0, 0)
        # PROC_THREAD_ATTRIBUTE_SECURITY_CAPABILITIES: no network capabilities.
        check(kernel.UpdateProcThreadAttribute(attrs, 0, 0x20009, c.byref(security),
                                               c.sizeof(security), None, None))
        startup = StartupInfoEx(cb=c.sizeof(StartupInfoEx), flags=1, show=0, attrs=c.addressof(attrs))
        info = ProcessInfo()
        check(kernel.CreateProcessW(str(exe), None, None, None, False, 0x80000,
                                    None, root, c.byref(startup), c.byref(info)))
        kernel.CloseHandle(ptr(info.thread))
        return info
    finally:
        kernel.DeleteProcThreadAttributeList(attrs)


def verify_isolation(process):
    token = ptr()
    check(advapi.OpenProcessToken(process, 8, c.byref(token)))
    try:
        for key, expected in [(29, 1), (30, 0)]:  # TokenIsAppContainer, TokenCapabilities
            buf = c.create_string_buffer(4096)
            length = uint()
            check(advapi.GetTokenInformation(token, key, buf, len(buf), c.byref(length)))
            assert uint.from_buffer(buf).value == expected, (key, uint.from_buffer(buf).value)
        print("AppContainer verified, capability count = 0")
    finally:
        kernel.CloseHandle(token)


def screenshot(hwnd, label):
    left, top, right, bottom = win32gui.GetWindowRect(hwnd)
    width, height = right - left, bottom - top
    raw = win32gui.GetWindowDC(hwnd)
    dc = win32ui.CreateDCFromHandle(raw)
    dest = dc.CreateCompatibleDC()
    bitmap = win32ui.CreateBitmap()
    bitmap.CreateCompatibleBitmap(dc, width, height)
    dest.SelectObject(bitmap)
    try:
        for _ in range(5):
            check(c.windll.user32.PrintWindow(hwnd, dest.GetSafeHdc(), 2))
            img = Image.frombuffer("RGB", (width, height), bitmap.GetBitmapBits(True),
                                   "raw", "BGRX", 0, 1)
            img.thumbnail((1100, 720))
            if img.getbbox():
                img.save(BUILD / f"smoke-{label}.png")
                break
            win32gui.ShowWindow(hwnd, 8)
            time.sleep(0.5)
        else:
            raise RuntimeError(f"blank window capture: {label}")
    finally:
        dest.DeleteDC()
        dc.DeleteDC()
        win32gui.ReleaseDC(hwnd, raw)
        win32gui.DeleteObject(bitmap.GetHandle())


@contextmanager
def running(exe, sid, root):
    info = launch(exe, sid, root)
    handle = ptr(info.process)
    windows = []
    try:
        verify_isolation(handle)

        def collect(hwnd, _):
            if (win32process.GetWindowThreadProcessId(hwnd)[1] == info.pid
                    and win32gui.GetWindowText(hwnd) == "Agenda"):
                windows.append(hwnd)
            return True

        for _ in range(150):
            win32gui.EnumWindows(collect, None)
            if windows:
                break
            if kernel.WaitForSingleObject(handle, 100) == 0:
                code = uint()
                kernel.GetExitCodeProcess(handle, c.byref(code))
                raise RuntimeError(f"startup failed: {code.value:#x}")
        assert windows, "Agenda window missing"
        # Render in the background without taking keyboard focus from the user.
        time.sleep(0.8)
        win32gui.ShowWindow(windows[0], 8)  # SW_SHOWNA
        win32gui.SetWindowPos(windows[0], 1, 0, 0, 0, 0, 0x13)  # bottom, no activate
        time.sleep(2)
        yield windows[0]
    finally:
        if windows and win32gui.IsWindow(windows[0]):
            win32gui.PostMessage(windows[0], 0x10, 0, 0)  # WM_CLOSE
        try:
            # With notifications enabled the first close hides the window.
            if (kernel.WaitForSingleObject(handle, 500) != 0 and windows
                    and win32gui.IsWindow(windows[0])
                    and not win32gui.IsWindowVisible(windows[0])):
                win32gui.PostMessage(windows[0], 0x10, 0, 0)
            if kernel.WaitForSingleObject(handle, 5000) != 0:
                kernel.TerminateProcess(handle, 1)
                kernel.WaitForSingleObject(handle, 5000)
                raise RuntimeError("Agenda failed to close")
        finally:
            kernel.CloseHandle(handle)


def read(db):
    with closing(sqlite3.connect(db.as_uri() + "?mode=ro", uri=True)) as conn:
        assert conn.execute("PRAGMA integrity_check").fetchone() == ("ok",)
        return {t: conn.execute(f"SELECT * FROM {t}").fetchall()
                for t in ["local_metadata", "task_lists", "tasks", "changes", "preferences", "milestones", "planners", "appointments", "cycles", "task_edges", "work_logs", "routines", "alarm_marks", "saved_filters", "task_files"]}


def resize_home(window, view):
    # Exercise both sides of the 760 logical pixel navigation breakpoint.
    left, top, right, bottom = win32gui.GetWindowRect(window)
    original, height = right - left, bottom - top
    scale = c.windll.user32.GetDpiForWindow(view) / 96
    border = original - win32gui.GetClientRect(window)[2]
    for target in (681, 1006, 681, None):
        width = original if target is None else round(target * scale) + border
        start = win32gui.GetClientRect(window)[2] + border
        win32gui.PostMessage(window, 0x231, 0, 0)  # WM_ENTERSIZEMOVE
        for step in range(1, 25):
            w = round(start + (width - start) * step / 24)
            win32gui.SetWindowPos(window, 1, 0, 0, w, height, 0x4012)
            time.sleep(0.012)
        win32gui.PostMessage(window, 0x232, 0, 0)  # WM_EXITSIZEMOVE
        time.sleep(0.6)
        assert c.windll.user32.SendMessageTimeoutW(window, 0, 0, 0, 2, 3000, None)
        assert win32gui.GetClientRect(view) == win32gui.GetClientRect(window)
        assert win32gui.GetClientRect(view)[2] == width - border
        label = f"resize-{target or 'restored'}"
        screenshot(window, label)
        with Image.open(BUILD / f"smoke-{label}.png") as frame:
            # A stale narrow frame leaves a black strip in the newly exposed area.
            strip = frame.crop((int(frame.width * .8), int(frame.height * .2),
                                int(frame.width * .95), int(frame.height * .8)))
            assert strip.convert("L").resize((1, 1)).getpixel((0, 0)) > 100, label
            # The green summary must actually reach the new right edge.
            band = frame.crop((int(frame.width * .85), 0, int(frame.width * .93),
                               int(frame.height * .4)))
            assert sum(1 for r, g, b in band.getdata()
                       if 220 <= r <= 231 and g - r >= 12 and b > r) > 100, label


def run(folder, sid):
    data = folder / "store"
    data.mkdir()

    os.environ["AGENDA_DATA_DIR"] = str(data)
    exe = shutil.copytree(RELEASE, folder / "app") / "agenda.exe"

    sid_text = c.c_wchar_p()
    check(advapi.ConvertSidToStringSidW(sid, c.byref(sid_text)))
    try:
        subprocess.run(["icacls", str(folder), "/grant",
                        f"*{sid_text.value}:(OI)(CI)RX", "/T", "/Q"], check=True)
        subprocess.run(["icacls", str(data), "/grant",
                        f"*{sid_text.value}:(OI)(CI)M", "/Q"], check=True)
        subprocess.run(["icacls", str(data), "/setintegritylevel", "(OI)(CI)L", "/Q"], check=True)
    finally:
        kernel.LocalFree(sid_text)
    db = data / "agenda.sqlite"
    assert not list(data.iterdir())
    with assets_drive(exe.parent / "data/flutter_assets") as root, running(exe, sid, root) as window:
        screenshot(window, "empty")
        initial = read(db)
        assert not initial["tasks"] and len(initial["task_lists"]) == 1
        view = win32gui.GetWindow(window, 5)
        assert win32gui.GetClassName(view).startswith("FLUTTER")
        resize_home(window, view)
        for ch in TITLE:
            c.windll.user32.SendMessageW(view, 0x102, ord(ch), 1)  # WM_CHAR
        time.sleep(2.5)  # Let the startup hotkey warning finish animating.
        # The composer spans the content pane with a fixed right inset.
        _, _, w, h = win32gui.GetClientRect(view)
        scale = c.windll.user32.GetDpiForWindow(view) / 96
        x = w - (72 if w / scale >= 760 else 64) * scale
        y = h - 45 * scale
        today = datetime.now().date().isoformat()
        coord = round(x) | (round(y) << 16)
        win32gui.PostMessage(view, 0x200, 0, coord)
        time.sleep(0.1)
        win32gui.PostMessage(view, 0x201, 1, coord)
        time.sleep(0.1)
        win32gui.PostMessage(view, 0x202, 0, coord)
        time.sleep(1)
        screenshot(window, "added")
        saved = read(db)
        assert len(saved["tasks"]) == 1 and TITLE in saved["tasks"][0], saved
        assert len(saved["changes"]) == 2
        with closing(sqlite3.connect(db.as_uri() + "?mode=ro", uri=True)) as conn:
            planned = conn.execute("SELECT planned FROM tasks").fetchone()[0]
            assert planned in (today, datetime.now().date().isoformat()), planned
    with assets_drive(exe.parent / "data/flutter_assets") as root, running(exe, sid, root) as window:
        screenshot(window, "reopened")
        view = win32gui.GetWindow(window, 5)
        scale = c.windll.user32.GetDpiForWindow(view) / 96
        # Open All Tasks to verify the scheduled task remains accessible.
        coord = round(90 * scale) | (round(182 * scale) << 16)
        for message in (0x200, 0x201, 0x202):
            win32gui.PostMessage(view, message, int(message == 0x201), coord)
        time.sleep(0.8)
        screenshot(window, "tasks")
        before = win32gui.GetWindowRect(window)

        def click(x, y):
            pos = round(x * scale) | (round(y * scale) << 16)
            for msg in (0x200, 0x201, 0x202):
                win32gui.PostMessage(view, msg, int(msg == 0x201), pos)
                time.sleep(0.06)
            time.sleep(0.5)

        click(370, 119)
        screenshot(window, "task-panel")
        assert win32gui.GetWindowRect(window) == before
        with Image.open(BUILD / "smoke-task-panel.png") as panel:
            gray = panel.convert("L")
            assert 50 < gray.getpixel((panel.width // 3, panel.height // 2)) < 160
            assert gray.getpixel((panel.width * 9 // 10, panel.height // 2)) > 180
        click(330, 340)
        screenshot(window, "task-dismissed")
        with Image.open(BUILD / "smoke-task-dismissed.png") as frame:
            assert frame.convert("L").getpixel((frame.width // 3, frame.height // 2)) > 180
        coord = round(90 * scale) | (round(140 * scale) << 16)
        for message in (0x200, 0x201, 0x202):
            win32gui.PostMessage(view, message, int(message == 0x201), coord)
        time.sleep(0.8)
        screenshot(window, "calendar")
        assert read(db) == saved
    assert read(db) == saved
    print("PASS: task", saved["tasks"][0][0], "device", saved["local_metadata"][0][1])
    execution_smoke(db, exe, sid)


def execution_smoke(db, exe, sid):
    # Seed only this test's private, closed SQLite database. Use UTC so the
    # machine's daylight-saving and display settings cannot change the fixture.
    while datetime.now(timezone.utc).second >= 50:
        time.sleep(0.5)
    now = datetime.now(timezone.utc)
    task = read(db)["tasks"][0][0]
    config = dict(enabled=True, clock="09:00", capacity=270, advance=0,
                  key="Ctrl+Alt+T", disabled=[], overrides={})
    with closing(sqlite3.connect(db)) as conn:
        conn.execute("UPDATE tasks SET planned=NULL, due=?, due_time=?, zone='UTC' WHERE id=?",
                     (now.strftime("%Y-%m-%d"), now.strftime("%H:%M"), task))
        conn.execute("INSERT INTO routines (id, created_us, updated_us, version, "
                     "modified_by, deleted, payload) VALUES ('routine',1,1,1,'smoke',0,?)",
                     (json.dumps(config),))
        conn.commit()
    with assets_drive(exe.parent / "data/flutter_assets") as root, running(exe, sid, root) as window:
        for _ in range(25):
            if read(db)["alarm_marks"]:
                break
            time.sleep(0.2)
        assert [row[0] for row in read(db)["alarm_marks"]] == ["due:" + task]
        time.sleep(0.3)
        screenshot(window, "reminder")
        # Deliver the Windows message only to this process. No global key
        # injection and no typing into another foreground application.
        win32gui.PostMessage(window, 0x312, 1001, (ord("T") << 16) | 3)
        time.sleep(0.8)
        screenshot(window, "capture")
        view = win32gui.GetWindow(window, 5)
        for ch in "快捷测试":
            c.windll.user32.SendMessageW(view, 0x102, ord(ch), 1)
        time.sleep(0.3)
        win32gui.PostMessage(view, 0x100, 13, 0x001C0001)
        win32gui.PostMessage(view, 0x101, 13, 0xC01C0001)
        time.sleep(0.9)
        screenshot(window, "captured")
        rows = read(db)["tasks"]
        assert len(rows) == 2 and any("快捷测试" in row for row in rows), rows
    with assets_drive(exe.parent / "data/flutter_assets") as root, running(exe, sid, root):
        data = read(db)
        assert len(data["tasks"]) == 2
        assert len(data["alarm_marks"]) == 1
        assert len([row for row in data["changes"] if row[1] == "alarm"]) == 1
    print("PASS: offline due alert, hotkey message, capture and restart")


if __name__ == "__main__":
    if not __debug__ or c.sizeof(ptr) != 8:
        raise RuntimeError("Use 64-bit Python without -O")
    c.windll.user32.SetProcessDPIAware()
    container_sid = ptr()
    name = "Agenda.Smoke." + uuid.uuid4().hex
    result = c.windll.userenv.CreateAppContainerProfile(
        name, name, "Agenda offline test", None, 0, c.byref(container_sid))
    if result:
        raise OSError(result)
    try:
        profile = Path(os.environ["LOCALAPPDATA"]) / "Packages" / name
        with tempfile.TemporaryDirectory(prefix="test-", dir=profile) as tmp:
            run(Path(tmp), container_sid)
    finally:
        advapi.FreeSid(container_sid)
        result = c.windll.userenv.DeleteAppContainerProfile(name)
        if result:
            raise OSError(result)
