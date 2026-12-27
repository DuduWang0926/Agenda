#include "flutter_window.h"

#include <optional>
#include <mmsystem.h>
#include <shlobj.h>
#include "resource.h"
#include "flutter/generated_plugin_registrant.h"

namespace {
using Value = flutter::EncodableValue;
constexpr UINT kTrayMessage = WM_APP + 31;
constexpr int kCapture = 1001;
const UINT kExplorerStarted = RegisterWindowMessageW(L"TaskbarCreated");

bool NotificationsAvailable() {
  DWORD enabled = 1;
  DWORD size = sizeof(enabled);
  RegGetValueW(HKEY_CURRENT_USER,
    L"Software\\Microsoft\\Windows\\CurrentVersion\\PushNotifications",
    L"ToastEnabled", RRF_RT_REG_DWORD, nullptr, &enabled, &size);
  QUERY_USER_NOTIFICATION_STATE state = QUNS_ACCEPTS_NOTIFICATIONS;
  SHQueryUserNotificationState(&state);
  return enabled != 0 && state == QUNS_ACCEPTS_NOTIFICATIONS;
}

std::wstring Wide(const std::string& text) {
  int length = MultiByteToWideChar(CP_UTF8, 0, text.c_str(), -1, nullptr, 0);
  std::wstring result(length, L'\0');
  if (length) MultiByteToWideChar(CP_UTF8, 0, text.c_str(), -1, result.data(), length);
  return result;
}
}

bool FlutterWindow::SetAppIcon(const std::vector<uint8_t>& png) {
  auto load = [&](int size) -> HICON {
    if (png.empty()) return nullptr;
    return CreateIconFromResourceEx(const_cast<BYTE*>(png.data()),
        static_cast<DWORD>(png.size()), TRUE, 0x00030000, size, size, 0);
  };
  HICON large = load(GetSystemMetrics(SM_CXICON));
  HICON smallIcon = load(GetSystemMetrics(SM_CXSMICON));
  if (!large || !smallIcon) {
    if (large) DestroyIcon(large);
    if (smallIcon) DestroyIcon(smallIcon);
    large = smallIcon = nullptr;
  }
  SendMessageW(GetHandle(), WM_SETICON, ICON_BIG, reinterpret_cast<LPARAM>(large));
  SendMessageW(GetHandle(), WM_SETICON, ICON_SMALL, reinterpret_cast<LPARAM>(smallIcon));
  if (installed_) {
    tray_.uFlags = NIF_ICON;
    tray_.hIcon = smallIcon ? smallIcon : LoadIcon(GetModuleHandle(nullptr), MAKEINTRESOURCE(IDI_APP_ICON));
    Shell_NotifyIconW(NIM_MODIFY, &tray_);
  }
  if (large_icon_) DestroyIcon(large_icon_);
  if (small_icon_) DestroyIcon(small_icon_);
  large_icon_ = large;
  small_icon_ = smallIcon;
  return png.empty() || large != nullptr;
}

bool FlutterWindow::InstallTray() {
  tray_.cbSize = sizeof(tray_);
  tray_.hWnd = GetHandle();
  tray_.uID = 1;
  tray_.uFlags = NIF_ICON | NIF_TIP | NIF_MESSAGE;
  tray_.uCallbackMessage = kTrayMessage;
  tray_.hIcon = small_icon_ ? small_icon_ : LoadIcon(GetModuleHandle(nullptr), MAKEINTRESOURCE(IDI_APP_ICON));
  wcscpy_s(tray_.szTip, L"Agenda");
  installed_ = Shell_NotifyIconW(NIM_ADD, &tray_) != FALSE;
  return installed_;
}

void FlutterWindow::Activate(const char* action) {
  HWND window = GetHandle();
  if (IsIconic(window)) ShowWindow(window, SW_RESTORE);
  ShowWindow(window, SW_SHOW);
  SetForegroundWindow(window);
  SetFocus(flutter_controller_->view()->GetNativeWindow());
  if (action) desktop_->InvokeMethod(action, nullptr);
}


FlutterWindow::FlutterWindow(const flutter::DartProject& project)
    : project_(project) {}

FlutterWindow::~FlutterWindow() {}

bool FlutterWindow::OnCreate() {
  if (!Win32Window::OnCreate()) {
    return false;
  }

  RECT frame = GetClientArea();

  // The size here must match the window dimensions to avoid unnecessary surface
  // creation / destruction in the startup path.
  flutter_controller_ = std::make_unique<flutter::FlutterViewController>(
      frame.right - frame.left, frame.bottom - frame.top, project_);
  // Ensure that basic setup of the controller was successful.
  if (!flutter_controller_->engine() || !flutter_controller_->view()) {
    return false;
  }
  RegisterPlugins(flutter_controller_->engine());
  desktop_ = std::make_unique<flutter::MethodChannel<Value>>(
      flutter_controller_->engine()->messenger(), "agenda/desktop",
      &flutter::StandardMethodCodec::GetInstance());
  desktop_->SetMethodCallHandler([this](const auto& call, auto result) {
    if (call.method_name() == "appIcon") {
      const auto* png = std::get_if<std::vector<uint8_t>>(call.arguments());
      result->Success(Value(png && SetAppIcon(*png)));
      return;
    }
    if (call.method_name() == "completed") {
      std::wstring path(32768, L'\0');
      const auto length = GetModuleFileNameW(nullptr, path.data(),
                                             static_cast<DWORD>(path.size()));
      if (!length || length >= path.size()) {
        result->Success(Value(false));
        return;
      }
      path.resize(length);
      path.resize(path.find_last_of(L"\\/") + 1);
      path += L"dlc\\MSToDoStyle\\completed.wav";
      const BOOL played = PlaySoundW(path.c_str(), nullptr,
                                     SND_FILENAME | SND_ASYNC | SND_NODEFAULT);
      result->Success(Value(played != FALSE));
      return;
    }
    const auto* arg = std::get_if<std::string>(call.arguments());
    if (!arg) { result->NotImplemented(); return; }
    if (call.method_name() == "appearance") {
      SetAppearance(*arg == "dark" ? 1 : *arg == "light" ? 0 : -1);
      result->Success();
      return;
    }
    if (call.method_name() == "configure") {
      reminders_ = !arg->empty() && arg->front() == '1';
      if (reminders_ && !installed_) InstallTray();
      if (!reminders_ && installed_) {
        Shell_NotifyIconW(NIM_DELETE, &tray_);
        installed_ = false;
      }
      UnregisterHotKey(GetHandle(), kCapture);
      int status = 0;
      if (arg->size() > 1) {
        UINT mods = MOD_NOREPEAT;
        if (arg->find("Ctrl+") != std::string::npos) mods |= MOD_CONTROL;
        if (arg->find("Alt+") != std::string::npos) mods |= MOD_ALT;
        if (arg->find("Shift+") != std::string::npos) mods |= MOD_SHIFT;
        if (!RegisterHotKey(GetHandle(), kCapture, mods,
                            static_cast<UINT>(arg->back()))) status |= 1;
      }
      if (reminders_ && (!installed_ || !NotificationsAvailable())) status |= 2;
      result->Success(Value(status));
    } else if (call.method_name() == "notify") {
      tray_.uFlags = NIF_INFO | NIF_REALTIME;
      tray_.dwInfoFlags = NIIF_INFO | NIIF_RESPECT_QUIET_TIME;
      wcscpy_s(tray_.szInfoTitle, L"Agenda");
      wcsncpy_s(tray_.szInfo, Wide(*arg).c_str(), _TRUNCATE);
      const bool sent = installed_ && Shell_NotifyIconW(NIM_MODIFY, &tray_);
      result->Success(Value(sent && NotificationsAvailable()));
    } else {
      result->NotImplemented();
    }
  });
  SetChildContent(flutter_controller_->view()->GetNativeWindow());

  flutter_controller_->engine()->SetNextFrameCallback([&]() {
    this->Show();
  });

  // Flutter can complete the first frame before the "show window" callback is
  // registered. The following call ensures a frame is pending to ensure the
  // window is shown. It is a no-op if the first frame hasn't completed yet.
  flutter_controller_->ForceRedraw();

  return true;
}

void FlutterWindow::OnDestroy() {
  if (installed_) Shell_NotifyIconW(NIM_DELETE, &tray_);
  installed_ = false;
  if (large_icon_) DestroyIcon(large_icon_);
  if (small_icon_) DestroyIcon(small_icon_);
  large_icon_ = small_icon_ = nullptr;
  desktop_.reset();
  if (flutter_controller_) {
    flutter_controller_ = nullptr;
  }

  Win32Window::OnDestroy();
}

LRESULT
FlutterWindow::MessageHandler(HWND hwnd, UINT const message,
                              WPARAM const wparam,
                              LPARAM const lparam) noexcept {
  if (message == kExplorerStarted && reminders_) {
    if (!InstallTray()) ShowWindow(hwnd, SW_SHOW);
    return 0;
  }
  if (message == WM_HOTKEY && wparam == kCapture && desktop_) {
    Activate("capture");
    return 0;
  }
  if (message == WM_CLOSE && installed_ && IsWindowVisible(hwnd)) {
    ShowWindow(hwnd, SW_HIDE);
    return 0;
  }
  if (message == kTrayMessage && desktop_) {
    if (lparam == NIN_BALLOONSHOW) {
      desktop_->InvokeMethod("shown", nullptr);
      return 0;
    }
    if (lparam == WM_LBUTTONUP || lparam == NIN_BALLOONUSERCLICK) {
      Activate(lparam == NIN_BALLOONUSERCLICK ? "alerts" : nullptr);
    } else if (lparam == WM_RBUTTONUP) {
      POINT point;
      GetCursorPos(&point);
      HMENU menu = CreatePopupMenu();
      AppendMenuW(menu, MF_STRING, 1, L"\u6253\u5f00 Agenda");
      AppendMenuW(menu, MF_STRING, 2, L"\u9000\u51fa");
      SetForegroundWindow(hwnd);
      int choice = TrackPopupMenu(menu, TPM_RETURNCMD | TPM_RIGHTBUTTON,
                                  point.x, point.y, 0, hwnd, nullptr);
      DestroyMenu(menu);
      if (choice == 1) Activate(nullptr);
      if (choice == 2) DestroyWindow(hwnd);
    }
    return 0;
  }
  // Give Flutter, including plugins, an opportunity to handle window messages.
  if (flutter_controller_) {
    std::optional<LRESULT> result =
        flutter_controller_->HandleTopLevelWindowProc(hwnd, message, wparam,
                                                      lparam);
    if (result) {
      return *result;
    }
  }

  switch (message) {
    case WM_EXITSIZEMOVE:
      Win32Window::MessageHandler(hwnd, message, wparam, lparam);
      if (flutter_controller_ && !IsIconic(hwnd)) {
        flutter_controller_->ForceRedraw();
      }
      return 0;
    case WM_FONTCHANGE:
      flutter_controller_->engine()->ReloadSystemFonts();
      break;
  }

  return Win32Window::MessageHandler(hwnd, message, wparam, lparam);
}
