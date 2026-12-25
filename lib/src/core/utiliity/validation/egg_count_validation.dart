import 'package:flutter/material.dart';

import '../../extensions/digits.dart';
import '../../extensions/localization.dart';
import 'validation.dart';

class EggCountValidation extends Validation<String> {
  const EggCountValidation();

  @override
  String? validate(BuildContext context, String? value) {
    final count = int.tryParse((value ?? '').toAsciiDigits());

    return count == null || count <= 0 ? context.locale.eggCountInvalid : null;
  }
}
