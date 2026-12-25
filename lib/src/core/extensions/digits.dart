const _banglaZero = 0x09E6;
const _asciiZero = 0x30;

/// Bangla and ASCII digits, converted both ways.
///
/// WHY: phone keyboards in Bangladesh type either kind, so every number
/// the user enters is read through [toAsciiDigits] first.
extension DigitConversion on String {
  String toAsciiDigits() => _shift(from: _banglaZero, to: _asciiZero);

  String toBanglaDigits() => _shift(from: _asciiZero, to: _banglaZero);

  String _shift({required int from, required int to}) {
    return String.fromCharCodes(
      runes.map((rune) {
        final digit = rune - from;

        return digit >= 0 && digit <= 9 ? to + digit : rune;
      }),
    );
  }
}
