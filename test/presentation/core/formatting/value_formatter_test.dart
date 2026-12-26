import 'package:egg_shop/src/domain/entities/money.dart';
import 'package:egg_shop/src/presentation/core/formatting/number_input_formatter.dart';
import 'package:egg_shop/src/presentation/core/formatting/value_formatter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(initializeDateFormatting);

  group('ValueFormatter', () {
    final bangla = ValueFormatter('bn');
    final english = ValueFormatter('en');

    test(
      'writes amounts with lakh commas, and paisa only when there are any',
      () {
        expect(bangla.money(const Money.taka(12345678)), '৳১,২৩,৪৫,৬৭৮');
        expect(bangla.money(const Money(1150)), '৳১১.৫০');
        expect(bangla.money(const Money(1105)), '৳১১.০৫');
        expect(bangla.money(Money.zero), '৳০');
        expect(english.money(const Money.taka(123456)), '৳1,23,456');
      },
    );

    test('leaves the sign to the words beside the amount', () {
      expect(bangla.money(const Money.taka(-500)), '৳৫০০');
    });

    test('what it puts in a field can be read back', () {
      const amount = Money(1234550);

      for (final format in [bangla, english]) {
        expect(Money.tryParse(format.editable(amount)), amount);
      }
    });

    test('writes days in Bangla', () {
      expect(bangla.date(DateTime(2026, 12, 25)), '২৫ ডিসেম্বর ২০২৬');
      expect(english.date(DateTime(2026, 12, 25)), '25 December 2026');
      expect(
        bangla.dateTime(DateTime(2026, 12, 25, 19, 5)),
        '২৫ ডিসে, ৭:০৫ পিএম',
      );
    });
  });

  group('NumberInputFormatter', () {
    String type(NumberInputFormatter formatter, String before, String after) {
      return formatter
          .formatEditUpdate(
            TextEditingValue(text: before),
            TextEditingValue(text: after),
          )
          .text;
    }

    test('shows either keyboard in the digits of the language', () {
      final bangla = NumberInputFormatter.money(languageCode: 'bn');
      final english = NumberInputFormatter.money(languageCode: 'en');

      expect(type(bangla, '', '12.5'), '১২.৫');
      expect(type(bangla, '', '১২'), '১২');
      expect(type(english, '', '১২'), '12');
    });

    test('keeps the old text when the new one is not a number', () {
      final money = NumberInputFormatter.money(languageCode: 'en');
      final count = NumberInputFormatter.count(languageCode: 'en');

      expect(type(money, '1.25', '1.255'), '1.25');
      expect(type(money, '1', '1a'), '1');
      expect(type(count, '10', '10.'), '10');
    });
  });
}
