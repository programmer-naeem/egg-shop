# ডিমের হিসাব · Egg Accounts

An account book for a wholesale egg shop, in Bangla. The owner writes down eggs sold to small shops (**dukan**) and eggs bought from farms (**khamar**), and always sees who owes what.

It works without internet. Everything is stored on the phone in SQLite, and copied to Google Drive or a file for safety.

| Home | Sell eggs | Statement | Account |
|---|---|---|---|
| ![Home](docs/images/home.png) | ![Sell eggs](docs/images/sell.png) | ![Statement](docs/images/statement.png) | ![Account](docs/images/account.png) |

## What it does

- **Dukan and farm lists** with the current due, search, and a button to take or pay money
- **Sell and buy eggs**: hen, duck or other; the total and the new due are worked out while typing
- **Part payment, full payment, or payment ahead** (shown as an advance)
- **Every entry kept**, with the due after each one; entries can be corrected or deleted
- **WhatsApp**: after each entry, one button opens the chat with that day's account typed in
- **Backup**: Google Drive by itself, or a JSON file saved, shared and brought back in
- Bangla and English, light and dark

## Run it

You need [Flutter](https://docs.flutter.dev/get-started/install) 3.47 or newer. CI uses 3.47.9; the tests also pass on 3.50.4, where `tool/check.dart` stops at notices about Flutter's planned move of `material.dart`.

```bash
flutter pub get
```

```bash
dart run build_runner build
```

On an Android phone or emulator (the real target):

```bash
flutter run
```

In Chrome, for a quick look. Keep the same port each time, because the browser stores the books per port:

```bash
flutter run -d chrome --web-port 5000
```

Google Drive sync needs a one-time setup: [docs/google_drive_setup.md](docs/google_drive_setup.md). Everything else works right away.

## Check it

Runs the format check, code generation, lints and all tests, as CI does:

```bash
dart run tool/check.dart
```

## Documentation

| Read | For |
|---|---|
| [docs/user_guide_bn.md](docs/user_guide_bn.md) | How the shop owner uses the app (বাংলা) |
| [docs/architecture.md](docs/architecture.md) | How the code is put together |
| [docs/data_and_backup.md](docs/data_and_backup.md) | Tables, the backup file, how sync works, adding a server |
| [docs/google_drive_setup.md](docs/google_drive_setup.md) | Turning on Google Drive |
| [docs/release.md](docs/release.md) | Building the app for the shop's phone |
| [docs/decisions.md](docs/decisions.md) | What was decided, and why |
| [CONTEXT.md](CONTEXT.md) | The words of this business |
| [AGENTS.md](AGENTS.md) | Rules for coding agents and people |

Built from [flutter_template](https://github.com/momshaddinury/flutter_template), following the [Flutter Engineering Guide](https://github.com/momshaddinury/flutter-engineering-guide) v0.4.0.
