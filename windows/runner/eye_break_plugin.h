#pragma once

#include <flutter/method_channel.h>
#include <flutter/plugin_registrar_windows.h>
#include <flutter/standard_method_codec.h>
#include <flutter/flutter_engine.h>

#include <memory>
#include <thread>
#include <atomic>
#include <mutex>
#include <functional>
#include <queue>
#include <string>
#include <windows.h>

class EyeBreakPlugin {
 public:
  EyeBreakPlugin(
      flutter::BinaryMessenger* messenger,
      flutter::FlutterEngine* engine);
  ~EyeBreakPlugin();

  static void RegisterWithRegistrar(flutter::PluginRegistrarWindows* registrar);

  // Вызывается из MessageHandler главного окна
  void ProcessMainThreadTasks();

 private:
  void HandleMethodCall(
      const flutter::MethodCall<flutter::EncodableValue>& method_call,
      std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result);

  void StartPolling();
  void StopPolling();
  void PollLoop();

  // Безопасная постановка задачи в очередь главного потока
  void PostToMainThread(std::function<void()> task);

  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>> command_channel_;
  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>> event_channel_;

  std::thread poll_thread_;
  std::atomic<bool> running_{ false };

  std::mutex tasks_mutex_;
  std::queue<std::function<void()>> tasks_;
  HWND main_hwnd_{ nullptr };

  static constexpr UINT WM_PLUGIN_TASK = WM_USER + 42;
};
