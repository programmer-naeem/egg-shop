import 'package:flutter/material.dart';

/// The amounts at the end of a row. They take the width they need, and the
/// text before them the rest; only when a phone is small or its text large
/// do they stop at [_maxShare] of the screen and wrap.
class RowEnd extends StatelessWidget {
  const RowEnd({required this.child, super.key});

  static const _maxShare = 0.4;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.sizeOf(context).width * _maxShare,
      ),
      child: child,
    );
  }
}
