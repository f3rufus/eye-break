#include "flutter_window.h"

#include <optional>

#include "flutter/generated_plugin_registrant.h"
#include "eye_break_plugin.h"

// Класс окна для трея
static const wchar_t* kTrayClassName = L"EyeBreakTrayClass";
static NOTIFYICONDATAW g_nid = {};
static bool g_tray_initialized = false;
static HWND g_tray_hwnd = nullptr;
static constexpr UINT WM_TRAYICON = WM_USER + 10;
static constexpr UINT ID_TRAY_OPEN = 1001;
static constexpr UINT ID_TRAY_QUIT = 1002;

FlutterWindow::FlutterWindow(const flutter::DartProject& project)
    : project_(project) {}

FlutterWindow::~FlutterWindow() {}

bool FlutterWindow::OnCreate() {
  if (!Win32Window::OnCreate()) {
    return false;
  }

  RECT frame = GetClientArea();

  flutter_controller_ = std::make_unique<flutter::FlutterViewController>(
      frame.right - frame.left, frame.bottom - frame.top, project_);

  if (!flutter_controller_->engine() || !flutter_controller_->view()) {
    return false;
  }

  RegisterPlugins(flutter_controller_->engine());

  eye_break_plugin_ = std::make_unique<EyeBreakPlugin>(
      flutter_controller_->engine()->messenger(),
      flutter_controller_->engine());

  SetChildContent(flutter_controller_->view()->GetNativeWindow());

  flutter_controller_->engine()->SetNextFrameCallback([&]() {
    this->Show();
  });

  flutter_controller_->ForceRedraw();

  // Инициализируем иконку в трее
  InitTrayIcon(GetHandle());

  return true;
}

void FlutterWindow::OnDestroy() {
  RemoveTrayIcon();
  eye_break_plugin_ = nullptr;
  if (flutter_controller_) {
    flutter_controller_ = nullptr;
  }
  Win32Window::OnDestroy();
}

void FlutterWindow::InitTrayIcon(HWND hwnd) {
  g_tray_hwnd = hwnd;
  g_nid.cbSize = sizeof(NOTIFYICONDATAW);
  g_nid.hWnd = hwnd;
  g_nid.uID = 1;
  g_nid.uFlags = NIF_ICON | NIF_MESSAGE | NIF_TIP;
  g_nid.uCallbackMessage = WM_TRAYICON;
  g_nid.hIcon = LoadIconW(GetModuleHandleW(nullptr), MAKEINTRESOURCEW(IDI_APP_ICON));
  if (!g_nid.hIcon) {
    g_nid.hIcon = LoadIconW(nullptr, IDI_APPLICATION);
  }
  wcscpy_s(g_nid.szTip, L"Eye Break");
  Shell_NotifyIconW(NIM_ADD, &g_nid);
  g_tray_initialized = true;
}

void FlutterWindow::RemoveTrayIcon() {
  if (g_tray_initialized) {
    Shell_NotifyIconW(NIM_DELETE, &g_nid);
    g_tray_initialized = false;
  }
}

void FlutterWindow::ShowTrayMenu(HWND hwnd) {
  POINT pt;
  GetCursorPos(&pt);

  HMENU menu = CreatePopupMenu();
  AppendMenuW(menu, MF_STRING, ID_TRAY_OPEN, L"Open Eye Break");
  AppendMenuW(menu, MF_SEPARATOR, 0, nullptr);
  AppendMenuW(menu, MF_STRING, ID_TRAY_QUIT, L"Quit");

  SetForegroundWindow(hwnd);
  TrackPopupMenu(menu, TPM_BOTTOMALIGN | TPM_LEFTALIGN,
                 pt.x, pt.y, 0, hwnd, nullptr);
  DestroyMenu(menu);
}

LRESULT FlutterWindow::MessageHandler(
    HWND hwnd, UINT const message,
    WPARAM const wparam,
    LPARAM const lparam) noexcept {

  // Задачи плагина на главном потоке
  if (message == WM_USER + 42) {
    if (eye_break_plugin_) {
      eye_break_plugin_->ProcessMainThreadTasks();
    }
    return 0;
  }

  // Иконка в трее
  if (message == WM_TRAYICON) {
    if (lparam == WM_LBUTTONDBLCLK) {
      ShowWindow(hwnd, SW_SHOW);
      SetForegroundWindow(hwnd);
      return 0;
    }
    if (lparam == WM_RBUTTONUP) {
      ShowTrayMenu(hwnd);
      return 0;
    }
    return 0;
  }

  // Команды меню трея
  if (message == WM_COMMAND) {
    switch (LOWORD(wparam)) {
      case ID_TRAY_OPEN:
        ShowWindow(hwnd, SW_SHOW);
        SetForegroundWindow(hwnd);
        return 0;
      case ID_TRAY_QUIT:
        RemoveTrayIcon();
        PostQuitMessage(0);
        return 0;
    }
  }

  // Перехватываем закрытие — прячем в трей
  if (message == WM_CLOSE) {
    ShowWindow(hwnd, SW_HIDE);
    return 0;
  }

  if (flutter_controller_) {
    std::optional<LRESULT> result =
        flutter_controller_->HandleTopLevelWindowProc(hwnd, message, wparam,
                                                      lparam);
    if (result) {
      return *result;
    }
  }

  switch (message) {
    case WM_FONTCHANGE:
      flutter_controller_->engine()->ReloadSystemFonts();
      break;
  }

  return Win32Window::MessageHandler(hwnd, message, wparam, lparam);
}
