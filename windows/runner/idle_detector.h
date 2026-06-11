#pragma once
#include <windows.h>

// Возвращает количество миллисекунд с момента последнего
// ввода пользователя (мышь, клавиатура)
DWORD GetIdleTimeMs();

// Возвращает true если пользователь бездействует дольше threshold_ms
bool IsUserIdle(DWORD threshold_ms);
