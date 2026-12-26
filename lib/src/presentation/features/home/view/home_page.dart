import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/dependency_injection.dart';
import '../../../../core/extensions/localization.dart';
import '../../../../domain/entities/day_book_entity.dart';
import '../../../../domain/entities/money.dart';
import '../../../../domain/entities/party_account_entity.dart';
import '../../../../domain/entities/party_entity.dart';
import '../../../core/application_state/today_provider/today_provider.dart';
import '../../../core/formatting/value_formatter.dart';
import '../../../core/party_type/party_type_ui.dart';
import '../../../core/router/party_navigation.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/content_width.dart';
import '../../../core/widgets/egg_picture.dart';
import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/entry_summary.dart';
import '../../../core/widgets/failure_view.dart';
import '../../../core/widgets/row_end.dart';
import '../../../core/widgets/surface_card.dart';
import '../../../core/widgets/text/typography.dart';
import '../../../core/widgets/tone_button.dart';
import '../riverpod/home_provider.dart';

part '../widgets/backup_reminder.dart';
part '../widgets/due_totals.dart';
part '../widgets/party_picker.dart';
part '../widgets/quick_actions.dart';
part '../widgets/today_summary.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final space = context.dimensions.space;
    final today = ref.watch(todayProvider);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: space.s16,
        toolbarHeight: context.dimensions.layout.appBarTall,
        title: Row(
          children: [
            EggPicture(height: context.dimensions.size.touch),
            Gap(space.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HeadingLevel2Text(context.locale.appTitle),
                  BodySmallText.muted(context.format.date(today)),
                ],
              ),
            ),
          ],
        ),
      ),
      body: ContentWidth(
        child: ListView(
          padding: EdgeInsets.all(space.s16),
          children: [
            const _BackupReminder(),
            const _DueTotals(),
            Gap(space.s16),
            const _QuickActions(),
            Gap(space.s24),
            const _TodaySummary(),
          ],
        ),
      ),
    );
  }
}
