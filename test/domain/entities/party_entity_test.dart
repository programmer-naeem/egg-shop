import 'package:egg_shop/src/domain/entities/money.dart';
import 'package:egg_shop/src/domain/entities/party_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PhoneNumber', () {
    test('adds the country code to a Bangladeshi number', () {
      const expected = '8801712345678';
      for (final phone in [
        '01712345678',
        '০১৭১২৩৪৫৬৭৮',
        '01712-345 678',
        '+8801712345678',
        '008801712345678',
      ]) {
        expect(PhoneNumber.toInternational(phone), expected, reason: phone);
      }
    });

    test('keeps a foreign number that carries its country code', () {
      expect(PhoneNumber.toInternational('+91 98765 43210'), '919876543210');
    });

    test('refuses what is not a phone number', () {
      for (final phone in ['', '0171234567', '12345', 'Rahim']) {
        expect(PhoneNumber.isValid(phone), isFalse, reason: '"$phone"');
      }
    });
  });

  test('is found by name, phone or note, whichever digits are typed', () {
    const party = PartyEntity(
      id: '1',
      type: PartyType.dukan,
      name: 'রহিম Store',
      phone: '01712345678',
      note: 'বাজার রোড',
      openingDue: Money.zero,
    );

    for (final query in ['', 'রহিম', 'store', '০১৭১২', 'বাজার']) {
      expect(party.matches(query), isTrue, reason: '"$query"');
    }
    expect(party.matches('করিম'), isFalse);
  });

  test('is found whichever way the keyboard writes য়', () {
    const oneCharacter = 'মা\u09DFের দো\u09DFা';
    const letterAndDot = 'মা\u09AF\u09BCের দো\u09AF\u09BCা';
    const party = PartyEntity(
      id: '1',
      type: PartyType.dukan,
      name: oneCharacter,
      phone: '',
      note: '',
      openingDue: Money.zero,
    );

    expect(party.matches(letterAndDot), isTrue);
    expect(party.matches(oneCharacter), isTrue);
  });
}
