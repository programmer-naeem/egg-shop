import 'package:egg_shop/src/domain/entities/ledger_entry_entity.dart';
import 'package:egg_shop/src/domain/entities/money.dart';
import 'package:egg_shop/src/domain/entities/party_entity.dart';
import 'package:egg_shop/src/domain/entities/party_ledger_entity.dart';
import 'package:flutter_test/flutter_test.dart';

const _party = PartyEntity(
  id: 'party',
  type: PartyType.dukan,
  name: 'Rahim Store',
  phone: '',
  note: '',
  openingDue: Money.taka(2000),
);

TradeEntity _trade(
  String id, {
  required int day,
  int hour = 9,
  EggType eggType = EggType.hen,
  Money unitPrice = const Money.taka(10),
  Money paid = Money.zero,
}) {
  return TradeEntity(
    id: id,
    partyId: _party.id,
    date: DateTime(2026, 12, day),
    createdAt: DateTime(2026, 12, 25, hour),
    eggType: eggType,
    quantity: 100,
    unitPrice: unitPrice,
    paid: paid,
  );
}

PaymentEntity _payment(String id, {required int day, required Money amount}) {
  return PaymentEntity(
    id: id,
    partyId: _party.id,
    date: DateTime(2026, 12, day),
    createdAt: DateTime(2026, 12, 25, 12),
    paid: amount,
  );
}

PartyLedgerEntity _ledger(List<LedgerEntryEntity> entries) {
  return PartyLedgerEntity(party: _party, entries: entries);
}

void main() {
  test('an account with no entries owes its opening due', () {
    expect(_ledger([]).due, const Money.taka(2000));
  });

  test('runs the due forward from the opening due, by business day', () {
    final ledger = _ledger([
      _payment('late', day: 24, amount: const Money.taka(500)),
      _trade('second', day: 23, hour: 11, paid: const Money.taka(400)),
      _trade('first', day: 23, hour: 10),
    ]);

    expect(
      [for (final line in ledger.lines) (line.entry.id, line.dueAfter)],
      [
        ('first', const Money.taka(3000)),
        ('second', const Money.taka(3600)),
        ('late', const Money.taka(3100)),
      ],
    );
    expect(ledger.due, const Money.taka(3100));
  });

  test('paying more than the due leaves an advance', () {
    final ledger = _ledger([
      _payment('p', day: 24, amount: const Money.taka(2500)),
    ]);

    expect(ledger.due, const Money.taka(-500));
    expect(ledger.due.isNegative, isTrue);
  });

  test('the due without an entry is what it was before that entry', () {
    final ledger = _ledger([
      _trade('t', day: 23, paid: const Money.taka(300)),
      _payment('p', day: 24, amount: const Money.taka(500)),
    ]);

    expect(ledger.dueWithout('t'), const Money.taka(1500));
    expect(ledger.dueWithout(null), ledger.due);
  });

  test('remembers the last price of each egg type', () {
    final ledger = _ledger([
      _trade('new', day: 24, unitPrice: const Money(1150)),
      _trade('old', day: 23, unitPrice: const Money(1100)),
      _trade('duck', day: 22, eggType: EggType.duck),
    ]);

    expect(ledger.lastPriceOf(EggType.hen), const Money(1150));
    expect(ledger.lastPriceOf(EggType.duck), const Money.taka(10));
    expect(ledger.lastPriceOf(EggType.other), isNull);
  });

  group('the statement of a day', () {
    final ledger = _ledger([
      _trade('before', day: 22),
      _trade('hen', day: 23, paid: const Money.taka(200)),
      _trade('duck', day: 23, hour: 10, eggType: EggType.duck),
      _payment('paid', day: 23, amount: const Money.taka(700)),
      _payment('after', day: 24, amount: const Money.taka(100)),
    ]);

    test('adds up everything of that day and nothing else', () {
      final statement = ledger.statementFor(DateTime(2026, 12, 23));

      expect(statement.trades.map((trade) => trade.id), ['hen', 'duck']);
      expect(statement.dueBefore, const Money.taka(3000));
      expect(statement.billed, const Money.taka(2000));
      expect(statement.paid, const Money.taka(900));
      expect(statement.dueAfter, const Money.taka(4100));
    });

    test('tells the due now apart from the due at the end of that day', () {
      final past = ledger.statementFor(DateTime(2026, 12, 23));
      final last = ledger.statementFor(DateTime(2026, 12, 24));

      expect(past.currentDue, const Money.taka(4000));
      expect(past.hasLaterEntries, isTrue);
      expect(last.hasLaterEntries, isFalse);
    });

    test('starts from the opening due on the first day', () {
      final first = ledger.statementFor(DateTime(2026, 12, 22));

      expect(first.dueBefore, const Money.taka(2000));
    });
  });
}
