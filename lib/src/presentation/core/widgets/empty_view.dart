import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../theme/theme.dart';
import 'egg_picture.dart';
import 'text/typography.dart';

/// What a list shows before it has anything: what is missing, and a button
/// for what to do about it.
class EmptyView extends StatelessWidget {
  const EmptyView({required this.message, this.action, super.key});

  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final space = context.dimensions.space;

    return Padding(
      padding: EdgeInsets.all(space.s24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          EggPicture(height: context.dimensions.size.control),
          Gap(space.s12),
          BodyText(message, textAlign: TextAlign.center),
          if (action case final action?) ...[Gap(space.s16), action],
        ],
      ),
    );
  }
}
