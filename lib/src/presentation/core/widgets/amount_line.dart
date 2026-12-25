import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// A label with its amount at the other end. When both do not fit, on a
/// small phone or with large text, the amount goes under the label instead
/// of being cut: a wrong-looking number is worse than a taller row.
class AmountLine extends StatelessWidget {
  const AmountLine({required this.label, required this.amount, super.key});

  final Widget label;
  final Widget amount;

  @override
  Widget build(BuildContext context) {
    return OverflowBar(
      alignment: MainAxisAlignment.spaceBetween,
      spacing: context.dimensions.space.s8,
      children: [label, amount],
    );
  }
}
