import 'package:egg_shop/src/core/base/result.dart';
import 'package:egg_shop/src/domain/entities/ledger_entry_entity.dart';
import 'package:egg_shop/src/domain/entities/money.dart';
import 'package:egg_shop/src/domain/entities/party_entity.dart';
import 'package:egg_shop/src/domain/failures/business_failure.dart';
import 'package:egg_shop/src/domain/use_cases/ledger_use_case.dart';
import 'package:egg_shop/src/domain/use_cases/party_use_case.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/test_books.dart';

void main() {
  late TestBooks books;
  late String partyId;

  setUp(() async {
    books = TestBooks();
    partyId = await books.addParty();
  });
  tearDown(() => books.close());

  Matcher isInvalidInput() => isA<Error<String, BusinessFailure>>().having(
    (result) => result.error,
    'error',
    isA<InvalidInput>(),
  );

  Future<Result<String, BusinessFailure>> saveTrade({
    int quantity = 10,
    Money unitPrice = const Money.taka(10),
    Money paid = Money.zero,
  }) {
    return SaveTradeUseCase(books.ledger).call(
      id: null,
      partyId: partyId,
      date: DateTime(2026, 12, 25),
      eggType: EggType.hen,
      quantity: quantity,
      unitPrice: unitPrice,
      paid: paid,
    );
  }

  test(
    'a trade needs eggs, a price, and a payment that is not negative',
    () async {
      expect(await saveTrade(quantity: 0), isInvalidInput());
      expect(await saveTrade(unitPrice: Money.zero), isInvalidInput());
      expect(await saveTrade(paid: const Money(-1)), isInvalidInput());
      expect(await books.dueOf(partyId), Money.zero);

      expect(await saveTrade(), isA<Success<String, BusinessFailure>>());
      expect(await books.dueOf(partyId), const Money.taka(100));
    },
  );

  test('a payment needs an amount', () async {
    final result = await SavePaymentUseCase(books.ledger).call(
      id: null,
      partyId: partyId,
      date: DateTime(2026, 12, 25),
      amount: Money.zero,
    );

    expect(result, isInvalidInput());
  });

  test('a party needs a name, and a phone number that works if any', () async {
    Future<Result<String, BusinessFailure>> save(String name, String phone) {
      return SavePartyUseCase(books.parties).call(
        id: null,
        type: PartyType.farm,
        name: name,
        phone: phone,
        note: '',
        openingDue: Money.zero,
      );
    }

    expect(await save('  ', ''), isInvalidInput());
    expect(await save('Karim Farm', '123'), isInvalidInput());

    final id = dataOf(await save(' Karim Farm ', ''));
    expect(dataOf(await books.parties.getParty(id)).name, 'Karim Farm');
  });
}
