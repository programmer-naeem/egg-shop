import 'package:egg_shop/src/core/base/result.dart';
import 'package:egg_shop/src/domain/entities/ledger_entry_entity.dart';
import 'package:egg_shop/src/domain/entities/money.dart';
import 'package:egg_shop/src/domain/entities/party_account_entity.dart';
import 'package:egg_shop/src/domain/entities/party_entity.dart';
import 'package:egg_shop/src/domain/failures/business_failure.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/test_books.dart';

void main() {
  late TestBooks books;

  setUp(() => books = TestBooks());
  tearDown(() => books.close());

  Future<List<PartyAccountEntity>> accounts([
    PartyType type = PartyType.dukan,
  ]) {
    return books.parties.watchAccounts(type).first;
  }

  test('the list and the account agree on the due', () async {
    final id = await books.addParty(openingDue: const Money.taka(2000));
    await books.trade(id, paid: const Money.taka(3000));
    await books.trade(id, eggType: EggType.duck, quantity: 7);
    await books.pay(id, const Money(12345));

    final listed = (await accounts()).single;

    // 2000 + 1150 - 3000 + 80.50 - 123.45
    expect(listed.due, const Money(10705));
    expect(listed.due, await books.dueOf(id));
    expect(listed.lastEntryDate, DateTime(2026, 12, 25));
  });

  test('lists each side apart, highest due first', () async {
    final small = await books.addParty(name: 'Small');
    final big = await books.addParty(name: 'Big');
    await books.addParty(name: 'Farm', type: PartyType.farm);
    await books.trade(small, quantity: 1);
    await books.trade(big, quantity: 50);

    expect((await accounts()).map((a) => a.party.name), ['Big', 'Small']);
    expect((await accounts(PartyType.farm)).map((a) => a.party.name), ['Farm']);
  });

  test('an advance does not lower what the others owe', () async {
    final ahead = await books.addParty(name: 'Ahead');
    await books.addParty(name: 'Behind', openingDue: const Money.taka(500));
    await books.pay(ahead, const Money.taka(200));

    expect((await accounts()).totalDue, const Money.taka(500));
  });

  test('editing an entry replaces it, in the due and in its place', () async {
    final id = await books.addParty();
    final tradeId = await books.trade(id);
    await books.trade(id, id: tradeId, quantity: 200);

    final ledger = (await books.ledger.watchLedger(id).first)!;
    expect(ledger.lines, hasLength(1));
    expect(ledger.due, const Money.taka(2300));
  });

  test('deleting an entry takes it out of the due', () async {
    final id = await books.addParty();
    final tradeId = await books.trade(id);
    dataOf(await books.ledger.deleteEntry(tradeId));

    expect(await books.dueOf(id), Money.zero);
    expect((await accounts()).single.due, Money.zero);
  });

  test('a deleted party leaves every list, and its day book lines', () async {
    final id = await books.addParty();
    await books.trade(id);
    dataOf(await books.parties.deleteParty(id));

    expect(await accounts(), isEmpty);
    expect(await books.ledger.watchLedger(id).first, isNull);
    final day = await books.ledger.watchDayBook(DateTime(2026, 12, 25)).first;
    expect(day.lines, isEmpty);
    expect(
      await books.parties.getParty(id),
      isA<Error<PartyEntity, BusinessFailure>>(),
    );
  });

  test('changing a party keeps its account', () async {
    final id = await books.addParty(openingDue: const Money.taka(100));
    await books.trade(id);
    dataOf(
      await books.parties.saveParty(
        id: id,
        type: PartyType.dukan,
        name: 'New name',
        phone: '01712345678',
        note: 'Bazar',
        openingDue: const Money.taka(300),
      ),
    );

    final account = (await accounts()).single;
    expect(account.party.name, 'New name');
    expect(account.due, const Money.taka(1450));
  });

  test('the day book holds one day, and totals each side', () async {
    final dukan = await books.addParty();
    final farm = await books.addParty(type: PartyType.farm);
    await books.trade(dukan, paid: const Money.taka(100));
    await books.trade(farm, quantity: 300, unitPrice: const Money.taka(10));
    await books.pay(dukan, const Money.taka(50));
    await books.trade(dukan, date: DateTime(2026, 12, 24));

    final day = await books.ledger.watchDayBook(DateTime(2026, 12, 25)).first;

    expect(day.lines, hasLength(3));
    expect(day.totalsFor(PartyType.dukan), (
      eggs: 100,
      billed: const Money.taka(1150),
      paid: const Money.taka(150),
    ));
    expect(day.totalsFor(PartyType.farm), (
      eggs: 300,
      billed: const Money.taka(3000),
      paid: Money.zero,
    ));
  });

  test('a list that is being watched follows every write', () async {
    final id = await books.addParty();
    final dues = <Money>[];
    final subscription = books.parties
        .watchAccounts(PartyType.dukan)
        .listen((accounts) => dues.add(accounts.single.due));
    await pumpEventQueue();
    await books.trade(id);
    await pumpEventQueue();
    await subscription.cancel();

    expect(dues, [Money.zero, const Money.taka(1150)]);
  });
}
