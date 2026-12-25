import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../../core/extensions/digits.dart';
import '../../../domain/entities/money.dart';

/// Writes amounts, counts and days the way the user's language does:
/// `৳১,২৩,৪৫০.৫০` and `২৫ ডিসেম্বর ২০২৬` in Bangla.
final class ValueFormatter {
  ValueFormatter(this.languageCode);

  final String languageCode;

  late final _count = NumberFormat('#,##,##0', languageCode);
  late final _paisa = NumberFormat('00', languageCode);
  late final _date = DateFormat('d MMMM y', languageCode);
  late final _shortDate = DateFormat('d MMM y', languageCode);
  late final _dateTime = DateFormat('d MMM, h:mm a', languageCode);

  String count(int value) => _count.format(value);

  /// Without a sign: the words beside it say who owes whom.
  String money(Money amount) => '৳${_amount(amount)}';

  /// For a text field: no taka sign and no commas.
  String editable(Money amount) => digits(_amount(amount).replaceAll(',', ''));

  String digits(String text) {
    return languageCode == 'bn' ? text.toBanglaDigits() : text;
  }

  String date(DateTime date) => digits(_date.format(date));
  String shortDate(DateTime date) => digits(_shortDate.format(date));

  /// WHY the replacing: `intl` has no Bangla for AM and PM.
  String dateTime(DateTime time) {
    final text = digits(_dateTime.format(time));

    return languageCode == 'bn'
        ? text.replaceFirst('AM', 'এএম').replaceFirst('PM', 'পিএম')
        : text;
  }

  String _amount(Money amount) {
    final paisa = amount.abs.paisa;
    final taka = _count.format(paisa ~/ 100);
    final rest = paisa % 100;

    return rest == 0 ? taka : '$taka.${_paisa.format(rest)}';
  }
}

extension ValueFormatterContext on BuildContext {
  ValueFormatter get format {
    return ValueFormatter(Localizations.localeOf(this).languageCode);
  }
}
