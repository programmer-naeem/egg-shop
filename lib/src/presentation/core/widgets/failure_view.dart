import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../../core/extensions/localization.dart';
import '../failure/business_failure_ui_mapper.dart';
import '../theme/theme.dart';

/// The standard full-body failure state. Hand it the raw error from an
/// `AsyncError`: a `BusinessFailure` renders its mapped copy, and anything
/// else degrades to the generic model, so no error type ever renders as a
/// blank screen.
///
/// ```dart
/// FailureView(error: error, onRetry: () => ref.invalidate(provider))
/// ```
///
/// The retry button appears only when the mapped action is retry and
/// [onRetry] is provided. Snackbar-shaped call sites use
/// `context.showFailure(error)` instead.
class FailureView extends StatelessWidget {
  const FailureView({required this.error, this.onRetry, super.key});

  final Object error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final model = BusinessFailureUIMapper.mapError(error, context.locale);

    return Center(
      child: Padding(
        padding: EdgeInsets.all(context.dimensions.space.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              size: context.dimensions.size.iconDisplay,
              color: context.color.text.muted,
            ),
            Gap(context.dimensions.space.s8),
            Text(model.message, textAlign: TextAlign.center),
            if (model.action == .retry && onRetry != null) ...[
              Gap(context.dimensions.space.s24),
              FilledButton(
                onPressed: onRetry,
                child: Text(context.locale.retry),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
