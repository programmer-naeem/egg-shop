import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/tone_button.dart';

class WhatsAppButton extends StatelessWidget {
  const WhatsAppButton({
    required this.label,
    required this.onPressed,
    super.key,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return ToneButton(
      label: label,
      icon: Icons.chat,
      tone: context.color.whatsApp,
      onPressed: onPressed,
    );
  }
}
