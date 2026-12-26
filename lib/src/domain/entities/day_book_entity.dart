import 'ledger_entry_entity.dart';
import 'money.dart';
import 'party_entity.dart';

typedef DayBookLine = ({PartyEntity party, LedgerEntryEntity entry});

/// Everything the shop did on one day, with every party.
final class DayBookEntity {
  const DayBookEntity({required this.lines});

  /// Newest first.
  final List<DayBookLine> lines;

  DayTotals totalsFor(PartyType type) {
    final entries = [
      for (final line in lines)
        if (line.party.type == type) line.entry,
    ];

    return (
      eggs: entries.whereType<TradeEntity>().fold(
        0,
        (sum, trade) => sum + trade.quantity,
      ),
      billed: entries.fold(Money.zero, (sum, entry) => sum + entry.billed),
      paid: entries.fold(Money.zero, (sum, entry) => sum + entry.paid),
    );
  }
}

typedef DayTotals = ({int eggs, Money billed, Money paid});
