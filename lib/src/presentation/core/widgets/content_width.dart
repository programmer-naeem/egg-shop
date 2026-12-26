import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// Keeps content to a readable column on a tablet or a computer. On a
/// phone it changes nothing.
class ContentWidth extends StatelessWidget {
  const ContentWidth({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: context.dimensions.layout.contentMaxWidth,
        ),
        child: child,
      ),
    );
  }
}
