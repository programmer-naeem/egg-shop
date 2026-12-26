import 'package:egg_shop/src/domain/entities/money.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Money.tryParse', () {
    test('reads taka and paisa in either kind of digit', () {
      expect(Money.tryParse('500'), const Money.taka(500));
      expect(Money.tryParse('11.5'), const Money(1150));
      expect(Money.tryParse('১১.০৫'), const Money(1105));
      expect(Money.tryParse('১,২৩,৪৫০'), const Money.taka(123450));
      expect(Money.tryParse(' 0 '), Money.zero);
    });

    test('refuses what is not an amount', () {
      for (final text in ['', '.', '.5', '5.', '1.234', '-5', 'abc', '1 2']) {
        expect(Money.tryParse(text), isNull, reason: '"$text"');
      }
    });
  });

  test('adds amounts a double would get wrong', () {
    final total = List.filled(
      3,
      const Money(10),
    ).fold(Money.zero, (sum, amount) => sum + amount);

    expect(total, const Money(30));
    expect(const Money(1115) * 333, const Money(371295));
  });
}
