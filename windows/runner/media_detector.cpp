#include "media_detector.h"

// WinRT headers для SMTC
#include <winrt/Windows.Media.Control.h>
#include <winrt/Windows.Foundation.h>
#include <winrt/Windows.Foundation.Collections.h>

using namespace winrt;
using namespace Windows::Media::Control;
using namespace Windows::Foundation;

static GlobalSystemMediaTransportControlsSessionManager g_manager{ nullptr };
static bool g_initialized = false;

bool MediaDetectorInit() {
    try {
        winrt::init_apartment();
        auto async_op = GlobalSystemMediaTransportControlsSessionManager::RequestAsync();
        g_manager = async_op.get();
        g_initialized = true;
        return true;
    } catch (...) {
        g_initialized = false;
        return false;
    }
}

bool IsMediaPlaying() {
    if (!g_initialized || !g_manager) return false;

    try {
        auto sessions = g_manager.GetSessions();
        for (auto const& session : sessions) {
            auto info = session.GetPlaybackInfo();
            auto status = info.PlaybackStatus();
            if (status == GlobalSystemMediaTransportControlsSessionPlaybackStatus::Playing) {
                return true;
            }
        }
    } catch (...) {
        // Если SMTC недоступен — не считаем что медиа играет
    }
    return false;
}

void MediaDetectorShutdown() {
    g_manager = nullptr;
    g_initialized = false;
}
