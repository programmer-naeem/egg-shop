import 'package:flutter/material.dart';

import '../../../core/extensions/localization.dart';
import 'business_failure_ui_mapper.dart';

extension MessengerContext on BuildContext {
  void showMessage(String message) {
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void showFailure(Object error) {
    showMessage(BusinessFailureUIMapper.mapError(error, locale).message);
  }
}
