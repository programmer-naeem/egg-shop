import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// The spinner inside a button. It takes the button's text colour.
class LoadingIndicator extends StatelessWidget {
  const LoadingIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: context.dimensions.size.iconLarge,
      height: context.dimensions.size.iconLarge,
      child: CircularProgressIndicator(
        color: DefaultTextStyle.of(context).style.color,
      ),
    );
  }
}
