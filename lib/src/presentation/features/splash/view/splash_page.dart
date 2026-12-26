import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import '../../../core/widgets/egg_picture.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.color.background.surface,
      body: Center(child: EggPicture(height: context.dimensions.layout.logo)),
    );
  }
}
