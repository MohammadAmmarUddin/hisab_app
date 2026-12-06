# Hisab

A small, offline-first monthly expense tracker for Android, built with Flutter.
Each month has one salary and a list of daily expenses. The remaining balance is
always salary − total spent.

All data stays on the device in a private SQLite database. There is no login, no
server, no analytics, and no network permission in the release app.

## Features

- Opens the current month automatically; swipe, use the arrows, or pick any month.
- Months are created on first visit.
- Set or edit the salary at any time; the summary recalculates immediately.
- Add, edit, and delete expenses with amount, note, and date.
- Expenses are grouped by day, newest first, with lazy pagination.
- Summary card: salary, total spent, remaining (red when negative).
- English and Bengali UI, Bengali numerals, bundled Noto Sans Bengali font.
- Light, dark, and system themes.
- Empty states, delete confirmation, and undo.

## Requirements

- Flutter 3.50.x (Dart 3.14) — developed and verified with Flutter 3.50.2.
- Android SDK (compile SDK 36) and a device or emulator (API 24+).
- No Android Studio is required, but its JDK can be used.

## Run

```bash
flutter pub get
flutter run
```

The app has one entry point (`lib/main.dart`) and no configuration or secrets.

## Test

```bash
flutter analyze
flutter test
```

The tests cover amount parsing/formatting, note sanitizing, balance arithmetic,
salary edits, expense add/edit/delete/undo, pagination, and day reordering.

## Build an APK

Debug:

```bash
flutter build apk --debug
```

Output: `build/app/outputs/flutter-apk/app-debug.apk`

Release with Dart obfuscation and split debug symbols:

```bash
flutter build apk --release --obfuscate --split-debug-info=build/debug-info
```

Output: `build/app/outputs/flutter-apk/app-release.apk`

For a Play Store bundle:

```bash
flutter build appbundle --release --obfuscate --split-debug-info=build/debug-info
```

The generated Gradle setup signs release builds with the debug key so the release
APK builds locally. Configure your own keystore before publishing.

## Privacy and security

- Data is stored only in the app-private SQLite database (`hisab.sqlite`).
- The release manifest contains no `INTERNET` permission. Debug/profile builds
  add it automatically for the Flutter tooling.
- Android backup and device-transfer rules explicitly exclude the database.
- No sensitive values are logged; there are no secrets or API keys.
- Release builds can be obfuscated (command above); keep the generated symbol
  folder private so crash reports remain symbolizable only by you.
- Uninstalling the app removes its local data.

## Project structure

```text
lib/
  core/          dates, money parsing/formatting, note sanitizing, theme
  data/          SQLite schema and repositories
  domain/        entities and balance model
  presentation/  month screen, sheets, controllers, settings
  l10n/          English and Bengali ARB files
test/            unit tests and repository fakes
assets/fonts/    bundled Noto Sans Bengali (OFL license included)
```

## Data and performance notes

- Money is stored as integer minor units (paisa); no floating-point arithmetic.
- Totals use SQLite `SUM`, never loading all expenses to add them in Dart.
- Expenses are paginated with keyset pagination (date, id) in pages of 60.
- The expenses index `(month_id, date DESC, id DESC)` supports grouping and pages.
- `months` has a unique `(year, month)` index; first access uses an idempotent
  insert instead of a read-then-write race.
- The UI lazily builds list rows and keeps each month's queries scoped to that month.
- Dates are stored as `YYYY-MM-DD` local calendar dates so timezone changes cannot
  shift an expense into another day.

## Scope

- Android first (the Flutter project is generated with Android only).
- Currency is Bangladeshi Taka (৳). Amounts are capped at ৳999,999,999.99.
- Notes are trimmed, whitespace-collapsed, stripped of control characters, and
  limited to 200 characters.
- Expense dates are constrained to the month being viewed, which keeps a month's
  ledger internally consistent.
- Months can be browsed from January 2000 through December 2100.
