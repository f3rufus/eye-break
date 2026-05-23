# Eye Break 👁️

**English** | [Русский](#русский)

A smart eye break reminder for Android that follows the **20-20-20 rule**: every 20 minutes, look at something 20 foots (~6 metres) away for 20 seconds to reduce digital eye strain.

Unlike most reminder apps, Eye Break only counts time while your screen is actually on and unlocked — so you won't get spammed with reminders when you're not using your device.

---

### History and Reason for Creation

My grandfather was diagnosed with macular degeneration, and doctors recommended that he avoid eye strain to slow down his vision loss. With no other entertainment, he spends a lot of time playing card games on his tablet, and of course, he forgets to take regular breaks, which are crucial. I started looking for an app that would remind him to take breaks only when he's actually using the tablet, rather than ringing every 20 minutes like a simple timer. But I couldn't find any such apps (maybe they exist, I just couldn't find them). So I decided to use AI to create my own app to solve this problem. I'm now making the app open source in the hopes that it will help someone else preserve their vision.

The app code is written using Claude. I've only verified the logic, localized it, and tested the app.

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

[MIT](LICENSE) © 2026 f3rufus

---

## Русский

Умное приложение-напоминалка для Android, реализующее **правило 20-20-20**: каждые 20 минут смотри на предмет в 20 футах (~6 метров) в течение 20 секунд — это снижает усталость глаз.

В отличие от большинства подобных приложений, Eye Break считает время **только пока экран включён и разблокирован**.

### История и причина создания

У моего дедушки выявили макулярную дистрофию сетчатки, и врачи рекомендовали ему не переутомлять глаза, чтобы замедлить потерю зрения. За отсутствием иных развлечений, он очень много времени проводит за игрой в карточные игры на планшете, и конечно же забывает делать регулярные перерывы, которые здесь крайне важны. Я стал искать приложение, которое бы могло напоминать ему сделать перерыв только когда он действительно пользуется планшетом, а не звенит каждые 20 минут как простой таймер. Но я не обнаружил ни одного такого приложения (возможно, они существуют, просто я не нашел). Тогда я решил с помощью AI написать собственное приложение для решения этой задачи. Теперь выкладываю приложение в открытый доступ в надежде, что приложение поможет кому-нибудь ещё сохранить своё зрение.

Код приложения написан с помощью Claude. Я только проверил логику, сделал локализацию и протестировал приложение.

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

### Лицензия

[MIT](LICENSE) © 2026 f3rufus
