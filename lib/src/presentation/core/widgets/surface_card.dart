import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// The white panel that groups things on a screen. Give it [onTap] to make
/// all of it a button.
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    required this.child,
    this.onTap,
    this.color,
    this.padding,
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;

  /// A tint in place of the plain surface.
  final Color? color;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color ?? context.color.background.surface,
      borderRadius: BorderRadius.circular(context.dimensions.radius.large),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: padding ?? EdgeInsets.all(context.dimensions.space.s16),
          child: child,
        ),
      ),
    );
  }
}
