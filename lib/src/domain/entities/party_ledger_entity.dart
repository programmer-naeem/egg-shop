import 'ledger_entry_entity.dart';
import 'money.dart';
import 'party_entity.dart';

/// An entry with the due it left behind.
typedef LedgerLine = ({LedgerEntryEntity entry, Money dueAfter});

/// A party's whole account: every entry, with a running due.
final class PartyLedgerEntity {
  PartyLedgerEntity({
    required this.party,
    required List<LedgerEntryEntity> entries,
  }) : lines = _runningLines(party.openingDue, entries);

  final PartyEntity party;

  /// Oldest first.
  final List<LedgerLine> lines;

  Money get due => lines.isEmpty ? party.openingDue : lines.last.dueAfter;

  LedgerEntryEntity? entryById(String id) {
    return lines
        .map((line) => line.entry)
        .where((entry) => entry.id == id)
        .firstOrNull;
  }

  /// The due without the entry [entryId], for when that entry is edited.
  Money dueWithout(String? entryId) {
    final entry = entryId == null ? null : entryById(entryId);

    return entry == null ? due : due - entry.dueChange;
  }

  /// The price last agreed with this party for [eggType].
  Money? lastPriceOf(EggType eggType) {
    return lines
        .map((line) => line.entry)
        .whereType<TradeEntity>()
        .where((trade) => trade.eggType == eggType)
        .lastOrNull
        ?.unitPrice;
  }

  DayStatementEntity statementFor(DateTime date) {
    final before = lines.where((line) => line.entry.date.isBefore(date));
    final entries = [
      for (final line in lines)
        if (line.entry.date == date) line.entry,
    ];

    return DayStatementEntity(
      party: party,
      date: date,
      entries: entries,
      dueBefore: before.isEmpty ? party.openingDue : before.last.dueAfter,
      currentDue: due,
    );
  }

  static List<LedgerLine> _runningLines(
    Money openingDue,
    List<LedgerEntryEntity> entries,
  ) {
    final sorted = [...entries]..sort(_oldestFirst);
    var due = openingDue;

    return [
      for (final entry in sorted)
        (entry: entry, dueAfter: due = due + entry.dueChange),
    ];
  }

  static int _oldestFirst(LedgerEntryEntity a, LedgerEntryEntity b) {
    final byDate = a.date.compareTo(b.date);
    if (byDate != 0) return byDate;
    final byCreation = a.createdAt.compareTo(b.createdAt);

    return byCreation != 0 ? byCreation : a.id.compareTo(b.id);
  }
}

/// One party's day, the way it is told to them on WhatsApp: what was due,
/// what was traded and paid, and what is due now.
final class DayStatementEntity {
  const DayStatementEntity({
    required this.party,
    required this.date,
    required this.entries,
    required this.dueBefore,
    required this.currentDue,
  });

  final PartyEntity party;
  final DateTime date;
  final List<LedgerEntryEntity> entries;
  final Money dueBefore;

  /// The due after every entry, later days included.
  final Money currentDue;

  List<TradeEntity> get trades => entries.whereType<TradeEntity>().toList();

  Money get billed => entries.fold(Money.zero, (sum, e) => sum + e.billed);
  Money get paid => entries.fold(Money.zero, (sum, e) => sum + e.paid);
  Money get dueAfter => dueBefore + billed - paid;

  /// Whether later entries have moved the due since this day.
  bool get hasLaterEntries => dueAfter != currentDue;
}
