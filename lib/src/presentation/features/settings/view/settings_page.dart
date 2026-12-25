import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';

import '../../../../core/extensions/localization.dart';
import '../../../../core/gen/l10n/app_localizations.dart';
import '../../../../domain/entities/backup_entity.dart';
import '../../../../domain/failures/business_failure.dart';
import '../../../core/application_state/localization_provider/localization_provider.dart';
import '../../../core/failure/failure_snack_bar.dart';
import '../../../core/formatting/value_formatter.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/content_width.dart';
import '../../../core/widgets/failure_view.dart';
import '../../../core/widgets/surface_card.dart';
import '../../../core/widgets/text/typography.dart';
import '../../../core/widgets/tone_button.dart';
import '../riverpod/settings_provider.dart';

part '../widgets/backup_file_card.dart';
part '../widgets/drive_card.dart';
part '../widgets/language_card.dart';
part '../widgets/shop_name_card.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  @override
  void initState() {
    super.initState();
    ref.listenManual(backupActionsProvider, (previous, next) {
      switch (next) {
        case AsyncData(value: final outcome?):
          context.showMessage(_messageFor(outcome));
        case AsyncError(error: Cancelled()):
          break;
        case AsyncError(error: InvalidInput()):
          context.showMessage(context.locale.importWrongFile);
        case AsyncError(error: Unauthenticated() || PermissionDenied()):
          context.showMessage(context.locale.driveNoAccess);
        case AsyncError(:final error):
          context.showFailure(error);
        default:
      }
    });
    ref.listenManual(shopNameProvider, (previous, next) {
      if (next case AsyncError(:final error)) context.showFailure(error);
    });
  }

  String _messageFor(BackupOutcome outcome) => switch (outcome) {
    DriveSynced() => context.locale.driveSynced,
    DriveDisconnected() => context.locale.driveDisconnected,
    BackupFileDelivered() => context.locale.backupFileReady,
    BackupFileImported(:final content) => context.locale.importDone(
      context.format.count(content.parties),
      context.format.count(content.entries),
    ),
  };

  @override
  Widget build(BuildContext context) {
    final space = context.dimensions.space;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: space.s16,
        title: HeadingLevel2Text(context.locale.settings),
      ),
      body: ContentWidth(
        child: ListView(
          padding: EdgeInsets.all(space.s16),
          children: [
            switch (ref.watch(backupStatusProvider)) {
              AsyncData(:final value) => Column(
                children: [
                  _DriveCard(status: value),
                  Gap(space.s12),
                  _BackupFileCard(status: value),
                ],
              ),
              AsyncError(:final error) => FailureView(
                error: error,
                onRetry: () => ref.invalidate(backupStatusProvider),
              ),
              AsyncLoading() => const Center(
                child: CircularProgressIndicator(),
              ),
            },
            Gap(space.s12),
            const _ShopNameCard(),
            Gap(space.s12),
            const _LanguageCard(),
          ],
        ),
      ),
    );
  }
}

class _CardHeading extends StatelessWidget {
  const _CardHeading({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: context.color.primary.strong),
        Gap(context.dimensions.space.s12),
        Expanded(child: HeadingLevel2Text(title)),
      ],
    );
  }
}
