import 'package:egg_shop/src/core/extensions/digits.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('converts every digit both ways and leaves the rest alone', () {
    expect('৳০১২৩৪৫৬৭৮৯.৫ টি'.toAsciiDigits(), '৳0123456789.5 টি');
    expect('0123456789 pcs'.toBanglaDigits(), '০১২৩৪৫৬৭৮৯ pcs');
  });
}
