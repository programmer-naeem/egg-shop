import '../../../core/gen/l10n/app_localizations.dart';
import '../../../domain/entities/ledger_entry_entity.dart';
import '../../../domain/entities/money.dart';
import '../../../domain/entities/party_entity.dart';
import '../../../domain/entities/party_ledger_entity.dart';
import '../formatting/value_formatter.dart';
import '../party_type/party_type_ui.dart';

/// Writes the WhatsApp messages. `*text*` is WhatsApp's bold.
final class PartyMessage {
  const PartyMessage({
    required this.l10n,
    required this.format,
    required this.shopName,
  });

  final AppLocalizations l10n;
  final ValueFormatter format;
  final String shopName;

  /// The day's account: eggs, bill, what was paid, and what is due now.
  String ofDay(DayStatementEntity statement) {
    final party = statement.party;
    final trades = statement.trades;

    return [
      ..._heading(party, statement.date),
      if (trades.isNotEmpty) ...[
        ...trades.map(_tradeLine),
        if (trades.length > 1)
          _line(l10n.totalPrice, format.money(statement.billed)),
        '',
      ],
      _dueLine(l10n.previousDue, statement.dueBefore),
      _line(party.type.paidLabel(l10n), format.money(statement.paid)),
      if (statement.hasLaterEntries)
        _dueLine(l10n.dueAfterDay, statement.dueAfter),
      '*${_dueLine(l10n.dueNow, statement.currentDue)}*',
    ].join('\n');
  }

  /// The due alone, as a reminder.
  String ofDue(PartyLedgerEntity ledger, DateTime today) {
    return [
      ..._heading(ledger.party, today),
      '*${_dueLine(l10n.dueNow, ledger.due)}*',
    ].join('\n');
  }

  List<String> _heading(PartyEntity party, DateTime date) => [
    if (shopName.isNotEmpty) '*$shopName*',
    _line(party.type.title(l10n), party.name),
    _line(l10n.date, format.date(date)),
    '',
  ];

  String _tradeLine(TradeEntity trade) {
    return l10n.messageTrade(
      trade.eggType.title(l10n),
      format.count(trade.quantity),
      format.money(trade.unitPrice),
      format.money(trade.billed),
    );
  }

  String _dueLine(String label, Money due) {
    return due.isNegative
        ? _line(l10n.advance, format.money(due))
        : _line(label, format.money(due));
  }

  String _line(String label, String value) => '$label: $value';
}
