#include "idle_detector.h"

DWORD GetIdleTimeMs() {
    LASTINPUTINFO lii;
    lii.cbSize = sizeof(LASTINPUTINFO);
    if (!GetLastInputInfo(&lii)) return 0;
    return GetTickCount() - lii.dwTime;
}

bool IsUserIdle(DWORD threshold_ms) {
    return GetIdleTimeMs() >= threshold_ms;
}
