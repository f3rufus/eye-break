#pragma once
#include <windows.h>

// Инициализирует SMTC-детектор. Вызывать один раз при старте.
bool MediaDetectorInit();

// Возвращает true если в системе сейчас воспроизводится
// аудио или видео (через SMTC — браузеры, Spotify и т.д.)
bool IsMediaPlaying();

// Освобождает ресурсы
void MediaDetectorShutdown();
