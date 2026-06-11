# Eye Break 👁️

**English** | [Русский](#русский)

A smart eye break reminder for Android that follows the **20-20-20 rule**: every 20 minutes, look at something 20 foots (~6 metres) away for 20 seconds to reduce digital eye strain.

Unlike most reminder apps, Eye Break only counts time while your screen is actually on and unlocked — so you won't get spammed with reminders when you're not using your device.

--- 

### How it works

- Timer starts when you unlock your screen
- Timer **pauses** when the screen turns off
- If the screen was off for **less than 1 minute** — the timer resumes from where it stopped (a brief interruption doesn't reset your progress)
- If the screen was off for **1 minute or more** — the timer resets (you've taken a real break)
- When the timer finishes, you get a notification reminding you to look into the distance

### Features

- ✅ Smart screen-aware timer (not just a dumb interval)
- ✅ Configurable interval: 5, 10, 15, 20, 25, 30, 45, or 60 minutes
- ✅ Light / Dark / System theme
- ✅ English and Russian interface
- ✅ Runs as a foreground service — survives in the background
- ✅ Auto-starts after device reboot
- ✅ No ads, no tracking, no internet permission

### Screenshots

> *(coming soon)*

### Download

- **F-Droid**: *(coming soon)*
- **Direct APK**: see [Releases](../../releases)

### Requirements

- Android 5.0 (API 21) or higher
- Notification permission (Android 13+)

### Building from source

```bash
# Clone the repository
git clone https://github.com/YOUR_USERNAME/eye_break.git
cd eye_break

# Install dependencies
flutter pub get

# Generate launcher icons
dart run flutter_launcher_icons

# Run in debug mode
flutter run

# Build release APK
flutter build apk --release
```

Flutter 3.x or higher is required. [Install Flutter](https://docs.flutter.dev/get-started/install)

### Project structure

```
lib/
├── main.dart                  # Entry point
├── app.dart                   # MaterialApp, theme, localization
├── screens/
│   └── home_screen.dart       # Main UI
├── services/
│   ├── timer_service.dart     # Platform channel bridge
│   └── permission_service.dart
└── l10n/                      # Localization strings
    ├── app_en.arb
    └── app_ru.arb

android/app/src/main/kotlin/.../
├── MainActivity.kt            # Platform channel host
├── EyeBreakForegroundService.kt  # Timer + screen tracking
└── BootReceiver.kt            # Auto-start on boot
```

### Contributing

Contributions are welcome! Please read [CONTRIBUTING.md](.github/CONTRIBUTING.md) first.

Some ideas for future improvements:
- [ ] Windows and Linux support
- [ ] Schedule (e.g. don't remind at night)
- [ ] Custom notification text

### License

This project is licensed under the **GNU General Public License v3 (GPLv3)**. 

You are free to use, modify, and distribute this source code, provided that any derivative works or copies are also kept open-source and published under the same **GNU GPL v3** license with attribution. Commercial use of this code in closed proproprietary software is strictly prohibited.

---

## Русский

Умное приложение-напоминалка для Android, реализующее **правило 20-20-20**: каждые 20 минут смотри на предмет в 20 футах (~6 метров) в течение 20 секунд — это снижает усталость глаз.

В отличие от большинства подобных приложений, Eye Break считает время **только пока экран включён и разблокирован**.

### Как это работает

- Таймер запускается когда разблокирован экран
- Таймер **приостанавливается** когда экран гаснет
- Если экран был отключен **меньше минуты** — таймер продолжается с того же места
- Но если экран был отключен **минуту и дольше** — таймер сбрасывается
- По истечении времени приходит уведомление с напоминанием сделать перерыв

### Возможности

- ✅ Умный таймер привязанный к экрану
- ✅ Настраиваемый интервал: 5, 10, 15, 20, 25, 30, 45 или 60 минут
- ✅ Светлая / тёмная / системная тема
- ✅ Русский и английский интерфейс
- ✅ Работает в фоне как foreground-сервис
- ✅ Автозапуск после перезагрузки
- ✅ Без рекламы, без слежки, без доступа в интернет

### Требования

- Android 5.0 (API 21) и выше
- Разрешение на уведомления (Android 13+)

### Сборка из исходников

```bash
git clone https://github.com/YOUR_USERNAME/eye_break.git
cd eye_break
flutter pub get
dart run flutter_launcher_icons
flutter run
```

### Идеи для дальнейшего развития приложения:
- [ ] Версии для Windows и Linux
- [ ] Расписание (например, не напоминать ночью)
- [ ] Пользовательский текст уведомлений

### 📄 Лицензия / License

Этот проект распространяется под свободной лицензией **GNU GPL v3**. 

Вы можете свободно использовать, изменять и распространять исходный код этого расширения, при условии, что любые производные работы или копии приложения также будут открыты и опубликованы под аналогичной лицензией **GNU GPL v3** с сохранением авторства. Коммерческое использование кода в закрытых проприетарных продуктах строго запрещено.
