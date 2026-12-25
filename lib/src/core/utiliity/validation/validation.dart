import 'package:flutter/material.dart';

export 'egg_count_validation.dart';
export 'money_validation.dart';
export 'phone_validation.dart';
export 'required_validation.dart';
export 'validation_impl.dart';

abstract class Validation<T> {
  const Validation();

  String? validate(BuildContext context, T? value);
}
