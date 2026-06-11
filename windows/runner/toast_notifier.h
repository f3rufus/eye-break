#pragma once
#include <string>

// Инициализирует Toast-уведомления.
// app_id — уникальный идентификатор приложения (например L"EyeBreak")
bool ToastNotifierInit(const std::wstring& app_id);

// Показывает Toast-уведомление с заголовком и текстом
void ShowToastNotification(
    const std::wstring& title,
    const std::wstring& body
);

void ToastNotifierShutdown();
