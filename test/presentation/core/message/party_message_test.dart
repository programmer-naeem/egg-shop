import 'package:egg_shop/src/core/gen/l10n/app_localizations_bn.dart';
import 'package:egg_shop/src/domain/entities/ledger_entry_entity.dart';
import 'package:egg_shop/src/domain/entities/money.dart';
import 'package:egg_shop/src/domain/entities/party_entity.dart';
import 'package:egg_shop/src/domain/entities/party_ledger_entity.dart';
import 'package:egg_shop/src/presentation/core/formatting/value_formatter.dart';
import 'package:egg_shop/src/presentation/core/message/party_message.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

PartyLedgerEntity _ledger(
  PartyType type,
  List<({int day, EggType? eggType, int quantity, int paid})> entries,
) {
  final party = PartyEntity(
    id: 'p',
    type: type,
    name: type == PartyType.dukan ? 'রহিম স্টোর' : 'করিম খামার',
    phone: '',
    note: '',
    openingDue: const Money.taka(2000),
  );

  return PartyLedgerEntity(
    party: party,
    entries: [
      for (final (index, e) in entries.indexed)
        if (e.eggType case final eggType?)
          TradeEntity(
            id: '$index',
            partyId: 'p',
            date: DateTime(2026, 12, e.day),
            createdAt: DateTime(2026, 12, e.day, 9, index),
            eggType: eggType,
            quantity: e.quantity,
            unitPrice: const Money(1150),
            paid: Money.taka(e.paid),
          )
        else
          PaymentEntity(
            id: '$index',
            partyId: 'p',
            date: DateTime(2026, 12, e.day),
            createdAt: DateTime(2026, 12, e.day, 9, index),
            paid: Money.taka(e.paid),
          ),
    ],
  );
}

void main() {
  setUpAll(initializeDateFormatting);

  PartyMessage message({String shopName = ''}) => PartyMessage(
    l10n: AppLocalizationsBn(),
    format: ValueFormatter('bn'),
    shopName: shopName,
  );

  test('a sale tells the eggs, the old due, the payment and the new due', () {
    final ledger = _ledger(PartyType.dukan, [
      (day: 25, eggType: EggType.hen, quantity: 500, paid: 3000),
    ]);

    expect(
      message(shopName: 'মায়ের দোয়া ডিম ঘর')
          .ofDay(ledger.statementFor(DateTime(2026, 12, 25))),
      '*মায়ের দোয়া ডিম ঘর*\n'
      'দোকান: রহিম স্টোর\n'
      'তারিখ: ২৫ ডিসেম্বর ২০২৬\n'
      '\n'
      'মুরগির ডিম: ৫০০টি × ৳১১.৫০ = ৳৫,৭৫০\n'
      '\n'
      'আগের বাকি: ৳২,০০০\n'
      'টাকা পেয়েছি: ৳৩,০০০\n'
      '*এখন মোট বাকি: ৳৪,৭৫০*',
    );
  });

  test('two kinds of eggs in a day share one message, with a total', () {
    final ledger = _ledger(PartyType.farm, [
      (day: 25, eggType: EggType.hen, quantity: 100, paid: 0),
      (day: 25, eggType: EggType.duck, quantity: 10, paid: 0),
    ]);
    final text = message().ofDay(ledger.statementFor(DateTime(2026, 12, 25)));

    expect(text, startsWith('খামার: করিম খামার\n'));
    expect(text, contains('হাঁসের ডিম: ১০টি × ৳১১.৫০ = ৳১১৫\n'));
    expect(text, contains('মোট দাম: ৳১,২৬৫\n'));
    expect(text, contains('টাকা দিয়েছি: ৳০\n'));
  });

  test('an old day tells the due then and the due now', () {
    final ledger = _ledger(PartyType.dukan, [
      (day: 24, eggType: null, quantity: 0, paid: 500),
      (day: 25, eggType: null, quantity: 0, paid: 500),
    ]);
    final text = message().ofDay(ledger.statementFor(DateTime(2026, 12, 24)));

    expect(text, contains('ওই দিনের শেষে বাকি: ৳১,৫০০\n'));
    expect(text, endsWith('*এখন মোট বাকি: ৳১,০০০*'));
  });

  test('paying ahead reads as an advance, not as a due', () {
    final ledger = _ledger(PartyType.dukan, [
      (day: 25, eggType: null, quantity: 0, paid: 2500),
    ]);

    expect(
      message().ofDue(ledger, DateTime(2026, 12, 25)),
      endsWith('*অগ্রিম জমা: ৳৫০০*'),
    );
  });
}
