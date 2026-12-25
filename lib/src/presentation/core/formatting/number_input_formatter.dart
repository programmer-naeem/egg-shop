import 'package:flutter/services.dart';

import '../../../core/extensions/digits.dart';

/// Keeps a number field to a number, and shows its digits in the user's
/// language whichever keyboard typed them.
class NumberInputFormatter extends TextInputFormatter {
  NumberInputFormatter.count({required this.languageCode})
    : _pattern = RegExp(r'^\d{0,7}$');

  NumberInputFormatter.money({required this.languageCode})
    : _pattern = RegExp(r'^\d{0,9}(\.\d{0,2})?$');

  final String languageCode;
  final RegExp _pattern;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final ascii = newValue.text.toAsciiDigits();
    if (!_pattern.hasMatch(ascii)) return oldValue;

    return newValue.copyWith(
      text: languageCode == 'bn' ? ascii.toBanglaDigits() : ascii,
    );
  }
}
