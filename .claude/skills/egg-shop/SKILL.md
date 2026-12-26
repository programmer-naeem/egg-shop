---
name: egg-shop
description: How to work on the egg shop account book app (ডিমের হিসাব) in this repository. Use for any change to its screens, ledger, dukan or farm accounts, WhatsApp message, SQLite tables, backup file, Google Drive sync, Bangla text or theme, and to set up, run, test or check the app.
---

# Working on the egg shop app

Rules are in `AGENTS.md`, words in `CONTEXT.md`, structure in `docs/architecture.md`. This file is the steps.

## Set up

Flutter 3.47.9, the version CI pins. Generated code is not in git, so after a clone:

```bash
flutter pub get
dart run build_runner build
```

Run `build_runner` again after changing a provider, table, model, route provider or `@freezed` class. Run `flutter gen-l10n` after changing an `.arb` file. A deleted source leaves its `.g.dart` or `.mapper.dart` behind; delete that too.

## Common changes

**Text.** Add the key to `intl_bn.arb` and `intl_en.arb`, run `flutter gen-l10n`, use `context.locale.<key>`. Write what a shop owner would say: short, no English technical words. Numbers and dates go through `context.format`, never `toString()`.

**A difference between dukan and farm.** One more getter in `presentation/core/party_type/party_type_ui.dart`.

**The WhatsApp message.** `presentation/core/message/party_message.dart`. `party_message_test.dart` holds the exact text; change it first. The statement page shows the same lines, so change `day_statement.dart` with it.

**A new field on a party or an entry**, in this order:
1. `tables.dart`, `schemaVersion`, a migration and its test (`docs/data_and_backup.md`)
2. `backup_model.dart` and `backup_mapper.dart`, with a default for old files
3. the entity, its mapper, the repository contract and implementation, the use case
4. the form, the screens, both `.arb` files

**A new egg type.** `EggType`, a colour in `ColorEgg`, `EggPicture`, `EggTypeUI`, both `.arb` files. Raise the backup version: an old app refuses a type it does not know.

**A new screen.** `Routes`, then `router/parts/`, then a folder in `features/`. Build it from what exists:

| Need | Use |
|---|---|
| A form page | `FormScaffold`, `LabelledField` |
| Buttons | `ToneButton`, `.tinted`, `.compact`; `WhatsAppButton` |
| A panel | `SurfaceCard` |
| A label with an amount | `AmountLine`; at the end of a row, `RowEnd` |
| Text | the widgets in `widgets/text/typography.dart` |
| Loading, empty, failed | `CircularProgressIndicator`, `EmptyView`, `FailureView` |
| A message or an error | `context.showMessage`, `context.showFailure` |
| "Are you sure?" | `ConfirmDialog.show` |

## Check your work

```bash
dart format .
dart run tool/check.dart
```

- `test/support/test_books.dart` gives a real SQLite in memory with a clock that moves. Prefer it to a fake.
- `test/app/account_book_test.dart` runs the owner's day through the whole app, and once on a small phone with large text. Add a step there for a new screen.

For a change people can see, look at it in a real browser. This walks through the main screens and saves a picture of each:

```bash
flutter build web --release --no-web-resources-cdn
node .claude/skills/egg-shop/scripts/walk_through.js build/web /tmp/egg-shop light
```

Use `dark` for the dark theme. It needs `playwright`. Look at the pictures: a passing run does not show a clipped word.

## Traps

- **Android needs `INTERNET` in the main manifest.** Debug builds get it anyway, so its absence shows only in release.
- **Google Drive cannot be tested here.** It needs the owner's Google Cloud setup and a real phone. `backup_repository_impl_test.dart` covers the logic with a fake Drive.
- **`web/sqlite3.wasm` and `web/drift_worker.js` must match** the `sqlite3` and `drift` versions in `pubspec.lock`. Replace them from those projects' GitHub releases when upgrading.
- **On web the books belong to one port.** Use `--web-port` with the same number.
- **`FlutterError` about `MergeSemantics` or overflow in tests is real.** Fix the widget, not the test.
