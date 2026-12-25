import 'digits.dart';

/// Text in one form for comparing, whatever keyboard typed it.
///
/// WHY: Bangla keyboards write য়, ড় and ঢ় either as one character or as a
/// letter and a dot. They look the same, and `contains` says they differ.
extension SearchText on String {
  String toSearchText() {
    return trim()
        .toAsciiDigits()
        .toLowerCase()
        .replaceAll('\u09DF', '\u09AF\u09BC')
        .replaceAll('\u09DC', '\u09A1\u09BC')
        .replaceAll('\u09DD', '\u09A2\u09BC');
  }
}
