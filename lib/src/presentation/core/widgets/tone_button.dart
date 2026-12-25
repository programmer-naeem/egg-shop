import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../theme/theme.dart';
import 'loading_indicator.dart';

enum _ToneButtonLook { filled, tinted, compact }

/// A button in the colour of one side of the business.
///
/// The plain one is the main action of a screen, [ToneButton.tinted] stands
/// beside it, and [ToneButton.compact] fits in a list row.
class ToneButton extends StatelessWidget {
  const ToneButton({
    required this.label,
    required this.tone,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    super.key,
  }) : _look = .filled;

  const ToneButton.tinted({
    required this.label,
    required this.tone,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    super.key,
  }) : _look = .tinted;

  const ToneButton.compact({
    required this.label,
    required this.tone,
    required this.onPressed,
    super.key,
  }) : _look = .compact,
       icon = null,
       isLoading = false;

  final String label;
  final ColorTone tone;
  final VoidCallback? onPressed;
  final IconData? icon;

  /// Shows a spinner and ignores taps.
  final bool isLoading;
  final _ToneButtonLook _look;

  @override
  Widget build(BuildContext context) {
    final dimensions = context.dimensions;
    final isFilled = _look == .filled;
    final isCompact = _look == .compact;
    final foreground = isFilled ? context.color.text.onPrimary : tone.strong;

    return FilledButton(
      onPressed: isLoading ? () {} : onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: isFilled ? tone.strong : tone.tint,
        foregroundColor: foreground,
        minimumSize: isCompact
            ? Size(dimensions.layout.none, dimensions.size.touch)
            : null,
        padding: EdgeInsets.symmetric(horizontal: dimensions.space.s12),
      ),
      child: isLoading
          ? const LoadingIndicator()
          : Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon case final icon?) ...[
                  Icon(icon, size: dimensions.size.iconLarge),
                  Gap(dimensions.space.s8),
                ],
                Flexible(child: Text(label, textAlign: TextAlign.center)),
              ],
            ),
    );
  }
}
