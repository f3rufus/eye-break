#ifndef RUNNER_FLUTTER_WINDOW_H_
#define RUNNER_FLUTTER_WINDOW_H_

#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>
#include <shellapi.h>

#include <memory>

#include "win32_window.h"
#include "eye_break_plugin.h"

// ID иконки приложения из Runner.rc
#define IDI_APP_ICON 101

class FlutterWindow : public Win32Window {
 public:
  explicit FlutterWindow(const flutter::DartProject& project);
  virtual ~FlutterWindow();

 protected:
  bool OnCreate() override;
  void OnDestroy() override;
  LRESULT MessageHandler(HWND window, UINT const message, WPARAM const wparam,
                         LPARAM const lparam) noexcept override;

 private:
  void InitTrayIcon(HWND hwnd);
  void RemoveTrayIcon();
  void ShowTrayMenu(HWND hwnd);

  flutter::DartProject project_;
  std::unique_ptr<flutter::FlutterViewController> flutter_controller_;
  std::unique_ptr<EyeBreakPlugin> eye_break_plugin_;
};

#endif  // RUNNER_FLUTTER_WINDOW_H_
