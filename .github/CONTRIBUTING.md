# Contributing to Eye Break

Thank you for your interest in contributing!

## Ways to contribute

- **Bug reports** — open an Issue describing what happened, what you expected, and your Android version
- **Feature suggestions** — open an Issue with the `enhancement` label
- **Code** — open a Pull Request (see below)
- **Translations** — add a new `.arb` file in `lib/l10n/` (e.g. `app_de.arb` for German)

## Pull Request process

1. Fork the repository
2. Create a branch: `git checkout -b feature/your-feature-name`
3. Make your changes
4. Test on a real device if possible
5. Open a PR with a clear description of what you changed and why

## Code style

- Follow standard Flutter/Dart conventions (`flutter analyze` should pass clean)
- Keep platform channel code (Kotlin) minimal — logic lives in Dart where possible
- Add comments in English

## Adding a new language

1. Copy `lib/l10n/app_en.arb` to `lib/l10n/app_XX.arb` (where XX is the language code)
2. Translate all values (keep the keys unchanged)
3. Add the locale to `supportedLocales` in `lib/app.dart`
4. Open a PR — that's it!

## Questions

Feel free to open an Issue if you're unsure about anything.
