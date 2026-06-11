#include "eye_break_plugin.h"

#include <flutter/method_channel.h>
#include <flutter/standard_method_codec.h>

#include <windows.h>
#include <chrono>
#include <string>
#include <iostream>

#include "idle_detector.h"
#include "toast_notifier.h"

static std::wstring ToWide(const std::string& str) {
    if (str.empty()) return {};
    int size = MultiByteToWideChar(CP_UTF8, 0, str.c_str(), -1, nullptr, 0);
    std::wstring result(size - 1, L'\0');
    MultiByteToWideChar(CP_UTF8, 0, str.c_str(), -1, result.data(), size);
    return result;
}

static EyeBreakPlugin* g_plugin = nullptr;

static void flog(const char* msg) {
    FILE* f = nullptr;
    _wfopen_s(&f, L"eye_break_debug.log", L"a");
    if (f) { fprintf(f, "%s\n", msg); fclose(f); }
}

EyeBreakPlugin::EyeBreakPlugin(
    flutter::BinaryMessenger* messenger,
    flutter::FlutterEngine* engine) {

  g_plugin = this;
  std::cout << "[Plugin] Constructor called" << std::endl;

  command_channel_ =
      std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
          messenger,
          "com.example.eye_break/service",
          &flutter::StandardMethodCodec::GetInstance());

  command_channel_->SetMethodCallHandler(
      [this](const auto& call, auto result) {
          HandleMethodCall(call, std::move(result));
      });

  event_channel_ =
      std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
          messenger,
          "com.example.eye_break/events",
          &flutter::StandardMethodCodec::GetInstance());

  ToastNotifierInit(L"com.example.EyeBreak");
  std::cout << "[Plugin] Initialized OK" << std::endl;
  flog("[Plugin] Initialized OK");
}

EyeBreakPlugin::~EyeBreakPlugin() {
  g_plugin = nullptr;
  StopPolling();
  ToastNotifierShutdown();
}

void EyeBreakPlugin::RegisterWithRegistrar(
    flutter::PluginRegistrarWindows* registrar) {}

void EyeBreakPlugin::ProcessMainThreadTasks() {
  std::queue<std::function<void()>> local_tasks;
  {
    std::lock_guard<std::mutex> lock(tasks_mutex_);
    std::swap(local_tasks, tasks_);
  }
  int count = 0;
  while (!local_tasks.empty()) {
    local_tasks.front()();
    local_tasks.pop();
    count++;
  }
  if (count > 0) {
    std::cout << "[Plugin] ProcessMainThreadTasks: ran " << count << " tasks" << std::endl;
  }
}

void EyeBreakPlugin::PostToMainThread(std::function<void()> task) {
  {
    std::lock_guard<std::mutex> lock(tasks_mutex_);
    tasks_.push(std::move(task));
  }
  if (main_hwnd_) {
    BOOL ok = ::PostMessage(main_hwnd_, WM_PLUGIN_TASK, 0, 0);
    if (!ok) {
      std::cout << "[Plugin] PostMessage FAILED! hwnd=" << main_hwnd_ << std::endl;
    }
  } else {
    std::cout << "[Plugin] PostToMainThread: main_hwnd_ is NULL!" << std::endl;
  }
}

void EyeBreakPlugin::HandleMethodCall(
    const flutter::MethodCall<flutter::EncodableValue>& method_call,
    std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) {

  const auto& method = method_call.method_name();
  std::cout << "[Plugin] HandleMethodCall: " << method << std::endl;

  if (method == "startService") {
    // Ищем HWND главного окна
    if (!main_hwnd_) {
      main_hwnd_ = ::FindWindowW(L"FLUTTER_RUNNER_WIN32_WINDOW", nullptr);
      std::cout << "[Plugin] HWND search result: "
                << (main_hwnd_ ? "FOUND" : "NOT FOUND")
                << " hwnd=" << main_hwnd_ << std::endl;
    }
    flog("[Plugin] startService called");
    StartPolling();
    result->Success();

  } else if (method == "stopService") {
    StopPolling();
    result->Success();

  } else if (method == "isServiceRunning") {
    result->Success(flutter::EncodableValue(running_.load()));

  } else if (method == "getStartupEnabled") {
    HKEY hKey;
    bool enabled = false;
    if (RegOpenKeyExW(HKEY_CURRENT_USER,
        L"SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Run",
        0, KEY_READ, &hKey) == ERROR_SUCCESS) {
      DWORD type = REG_SZ;
      DWORD size = 0;
      if (RegQueryValueExW(hKey, L"Eye Break", nullptr,
          &type, nullptr, &size) == ERROR_SUCCESS) {
        enabled = true;
      }
      RegCloseKey(hKey);
    }
    result->Success(flutter::EncodableValue(enabled));

  } else if (method == "setStartupEnabled") {
    const auto* args =
        std::get_if<flutter::EncodableMap>(method_call.arguments());
    bool enable = false;
    if (args) {
      auto it = args->find(flutter::EncodableValue("enabled"));
      if (it != args->end())
        enable = std::get<bool>(it->second);
    }
    HKEY hKey;
    if (RegOpenKeyExW(HKEY_CURRENT_USER,
        L"SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Run",
        0, KEY_SET_VALUE, &hKey) == ERROR_SUCCESS) {
      if (enable) {
        wchar_t exePath[MAX_PATH];
        GetModuleFileNameW(nullptr, exePath, MAX_PATH);
        std::wstring value = L"\"" + std::wstring(exePath) + L"\"";
        RegSetValueExW(hKey, L"Eye Break", 0, REG_SZ,
            reinterpret_cast<const BYTE*>(value.c_str()),
            static_cast<DWORD>((value.size() + 1) * sizeof(wchar_t)));
      } else {
        RegDeleteValueW(hKey, L"Eye Break");
      }
      RegCloseKey(hKey);
    }
    result->Success();

  } else if (method == "showNotification") {
    const auto* args =
        std::get_if<flutter::EncodableMap>(method_call.arguments());
    std::wstring title = L"Eye Break";
    std::wstring body;
    if (args) {
      auto it = args->find(flutter::EncodableValue("title"));
      if (it != args->end())
        title = ToWide(std::get<std::string>(it->second));
      it = args->find(flutter::EncodableValue("body"));
      if (it != args->end())
        body = ToWide(std::get<std::string>(it->second));
    }
    flog("[Plugin] showNotification called");
    ShowToastNotification(title, body);
    result->Success();

  } else if (method == "exitApp") {
    // Полный выход из приложения
    result->Success();
    ::PostQuitMessage(0);

  } else {
    result->NotImplemented();
  }
}

void EyeBreakPlugin::StartPolling() {
  StopPolling();
  running_ = true;
  std::cout << "[Plugin] StartPolling" << std::endl;
  poll_thread_ = std::thread([this]() { PollLoop(); });
}

void EyeBreakPlugin::StopPolling() {
  running_ = false;
  if (poll_thread_.joinable())
    poll_thread_.join();
}

void EyeBreakPlugin::PollLoop() {
  HRESULT hr = CoInitializeEx(nullptr, COINIT_MULTITHREADED);
  bool com_initialized = SUCCEEDED(hr);
  std::cout << "[Plugin] PollLoop started, COM=" << (com_initialized ? "OK" : "FAIL") << std::endl;
  flog("[Plugin] PollLoop started");

  bool last_active = true;

  while (running_) {
    std::this_thread::sleep_for(std::chrono::milliseconds(1000));
    if (!running_) break;

    bool idle = IsUserIdle(3000);
    bool is_active = !idle;

    if (is_active != last_active) {
      last_active = is_active;
      const std::string method_name = is_active ? "reportActivity" : "reportIdle";
      std::cout << "[Plugin] Activity changed: " << method_name << std::endl;
      flog(("[Plugin] Activity: " + method_name).c_str());
      PostToMainThread([this, method_name]() {
        event_channel_->InvokeMethod(method_name, nullptr);
      });
    }
  }

  if (com_initialized) CoUninitialize();
  std::cout << "[Plugin] PollLoop stopped" << std::endl;
}
