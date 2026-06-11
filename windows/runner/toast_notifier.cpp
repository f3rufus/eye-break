#include "toast_notifier.h"

#include <winrt/Windows.UI.Notifications.h>
#include <winrt/Windows.Data.Xml.Dom.h>
#include <winrt/Windows.Foundation.h>
#include <cstdio>

using namespace winrt;
using namespace Windows::UI::Notifications;
using namespace Windows::Data::Xml::Dom;

static std::wstring g_app_id;
static bool g_initialized = false;

static void log(const char* msg) {
    FILE* f = nullptr;
    _wfopen_s(&f, L"eye_break_toast.log", L"a");
    if (f) { fprintf(f, "%s\n", msg); fclose(f); }
}

bool ToastNotifierInit(const std::wstring& app_id) {
    g_app_id = app_id;
    g_initialized = true;
    log("ToastNotifierInit OK");
    return true;
}

void ShowToastNotification(
    const std::wstring& title,
    const std::wstring& body)
{
    log("ShowToastNotification called");
    if (!g_initialized) { log("Not initialized"); return; }

    try {
        std::wstring xml =
            L"<toast>"
            L"<visual><binding template='ToastGeneric'>"
            L"<text>" + title + L"</text>"
            L"<text>" + body + L"</text>"
            L"</binding></visual>"
            L"</toast>";

        XmlDocument doc;
        doc.LoadXml(xml);

        auto notifier = ToastNotificationManager::CreateToastNotifier(g_app_id);
        ToastNotification notification{ doc };
        notifier.Show(notification);
        log("Toast shown OK");
    } catch (...) {
        log("Toast FAILED with exception");
    }
}

void ToastNotifierShutdown() {
    g_initialized = false;
}
