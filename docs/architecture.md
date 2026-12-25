# Architecture

Layered clean architecture with Riverpod. Each layer calls only the one below it:

```mermaid
flowchart LR
  W[Widget] --> N[Notifier / provider] --> U[Use case] --> R[Repository] --> S[Service]
  S --> DB[(SQLite)]
  S --> GD[Google Drive]
  S --> OS[WhatsApp, files]
```

| Layer | Folder in `lib/src` | Holds |
|---|---|---|
| Presentation | `presentation/` | Screens, state for one screen, theme, router |
| Domain | `domain/` | The business: entities with their rules, use cases, repository contracts. No Flutter. |
| Data | `data/` | SQLite, Google Drive, files, and the repositories that use them |
| Core | `core/` | Wiring (`di/`), `Result`, validation, languages |

## Where things are

| To find | Look in |
|---|---|
| How a due, a statement or an advance is worked out | `domain/entities/party_ledger_entity.dart` |
| Money | `domain/entities/money.dart` |
| When a backup is due | `domain/entities/backup_entity.dart` |
| Tables and queries | `data/services/database/` |
| Backup and sync | `data/repositories/backup_repository_impl.dart` |
| The WhatsApp message | `presentation/core/message/party_message.dart` |
| Words and colours of dukan and farm | `presentation/core/party_type/party_type_ui.dart` |
| All text on screen | `core/localization/intl_bn.arb`, `intl_en.arb` |
| Colours, sizes, fonts | `presentation/core/theme/` |

## Screens

| Feature folder | Screens |
|---|---|
| `home/` | Due totals, quick actions, today |
| `party/` | The dukan list and the farm list (one page, two types), add and edit |
| `ledger/` | A party's account, the sell/buy and payment forms, the statement |
| `settings/` | Drive, backup file, shop name, language |

**Dukan and farm share every screen and table.** `PartyType` picks the words, colour and direction. Something that differs between them goes in `party_type_ui.dart`, not in an `if` on a page.

## What happens when a sale is saved

1. `TradeForm` checks the fields and calls the `SavedEntry` notifier.
2. `SaveTradeUseCase` checks the business rules, then calls `LedgerRepository`.
3. The repository writes one row to SQLite.
4. SQLite tells every open query. The lists, the account and the home page update by themselves; nothing is refreshed by hand.
5. The form is replaced by the statement page, with the WhatsApp button.

## Speed

A list shows its due with one SQL sum over indexed rows, and long lists build only the rows on screen. At 20 entries a day the books grow by about 7,000 small rows a year, which SQLite handles easily.

The rules behind the code are in [AGENTS.md](../AGENTS.md). Routes are in [router.md](router.md).
