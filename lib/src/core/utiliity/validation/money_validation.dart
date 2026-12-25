import 'package:flutter/material.dart';

import '../../../domain/entities/money.dart';
import '../../extensions/localization.dart';
import 'validation.dart';

/// An amount of money. An empty field passes: pair it with
/// [RequiredValidation] when the amount must be there.
class MoneyValidation extends Validation<String> {
  const MoneyValidation({this.isZeroAllowed = true});

  final bool isZeroAllowed;

  @override
  String? validate(BuildContext context, String? value) {
    if (value == null || value.trim().isEmpty) return null;

    final amount = Money.tryParse(value);
    if (amount == null) return context.locale.amountInvalid;
    if (amount.isZero && !isZeroAllowed) return context.locale.amountZero;

    return null;
  }
}
