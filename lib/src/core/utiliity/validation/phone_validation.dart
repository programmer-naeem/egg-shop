import 'package:flutter/material.dart';

import '../../../domain/entities/party_entity.dart';
import '../../extensions/localization.dart';
import 'validation.dart';

/// A phone number that WhatsApp can open. An empty field passes.
class PhoneValidation extends Validation<String> {
  const PhoneValidation();

  @override
  String? validate(BuildContext context, String? value) {
    if (value == null || value.trim().isEmpty) return null;

    return PhoneNumber.isValid(value) ? null : context.locale.phoneInvalid;
  }
}
