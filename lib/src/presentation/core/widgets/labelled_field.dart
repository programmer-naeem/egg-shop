import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../theme/theme.dart';
import 'text/typography.dart';

/// A field under its label. The label stays in view while the user types,
/// unlike a hint.
class LabelledField extends StatelessWidget {
  const LabelledField({required this.label, required this.child, super.key});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // WHY: a screen reader says the label together with the field, so
        // it must not also stop at the text above it.
        ExcludeSemantics(child: BodyStrongText(label)),
        Gap(context.dimensions.space.s8),
        Semantics(label: label, child: child),
      ],
    );
  }
}
