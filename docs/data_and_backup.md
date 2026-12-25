# Data and backup

## Tables

SQLite, through [drift](https://drift.simonbinder.eu). Defined in `lib/src/data/services/database/tables.dart`.

**`parties`**: `id`, `type` (dukan, farm), `name`, `phone`, `note`, `opening_due`

**`ledger_entries`**: `id`, `party_id`, `entry_date` (`YYYY-MM-DD`), `egg_type`, `quantity`, `unit_price`, `paid`. A payment has no egg type, quantity or price.

**`backup_states`**: one row about this phone: when it last synced and exported. Never part of a backup.

The first two also have `created_at`, `updated_at` and `deleted_at`. Amounts are paisa; times are UTC milliseconds.

Three things make the books safe to merge:

1. **Random ids**, so records made on two phones never clash.
2. **`updated_at`**, so the newer copy of a record wins.
3. **`deleted_at`** instead of deleting, so a deletion also reaches the other copy.

## Changing a table

The phone may hold the only copy of the books. Always, in this order:

1. Change `tables.dart` and raise `schemaVersion` in `ledger_database_service.dart`.
2. Add an `onUpgrade` step ([drift migrations](https://drift.simonbinder.eu/migrations/)), and a test that opens an old database.
3. Add the field to `backup_model.dart` and `backup_mapper.dart`, with a default for old files. Raise `currentVersion` only when an old app could misread the new file.

## The backup file

One JSON file with every record, deleted ones included:

```json
{
  "format": "egg-shop-backup",
  "version": 1,
  "exportedAt": "2026-12-25T10:00:00.000Z",
  "parties": [{ "id": "…", "type": "dukan", "name": "রহিম স্টোর", "openingDue": 200000, "…": "…" }],
  "entries": [{ "id": "…", "partyId": "…", "date": "2026-12-25", "eggType": "hen", "quantity": 500, "unitPrice": 1150, "paid": 300000, "…": "…" }]
}
```

Bringing a file in **merges** it: new records are added, the newer copy of a shared record wins, and nothing on the phone is lost. A file with anything wrong in it is refused whole.

## Google Drive sync

One file, `egg-shop-backup.json`, in the owner's own Drive. The app can see only files it made.

A sync downloads the file, merges it into the books, then uploads the result. So a new phone gets its books back by pressing sync once, and two phones end up the same.

**The scheduler** (`auto_sync_provider.dart`) looks when the app opens or comes back, and every 15 minutes while it is open. It syncs when the user has turned Drive on, something changed, and the last sync is over an hour old. It never opens a sign-in screen. While the app is closed nothing changes, so nothing needs to be sent; the next open sends what is left.

Not covered: if two phones edit the *same* record before syncing, the later edit wins whole.

## Adding a server later

The network layer from the template is still here and tested, unused: `data/services/network/`, described in [network.md](network.md). To sync with an API:

1. Point `Endpoints` and `RestClient` at the server. The backup JSON above can be the request body.
2. Add a repository method beside `syncWithDrive` that does the same three steps: get, `mergeBooks`, send.
3. When sending everything grows slow, send only rows with `updated_at` after the last sync. The column is there for this.

No screen and no table has to change.
