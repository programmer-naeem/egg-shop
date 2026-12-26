import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';

import '../../../../core/extensions/localization.dart';
import '../../../../domain/entities/ledger_entry_entity.dart';
import '../../../../domain/entities/money.dart';
import '../../../../domain/entities/party_ledger_entity.dart';
import '../../../../domain/failures/business_failure.dart';
import '../../../core/failure/failure_snack_bar.dart';
import '../../../core/formatting/value_formatter.dart';
import '../../../core/message/party_message.dart';
import '../../../core/party_type/party_type_ui.dart';
import '../../../core/router/party_navigation.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/amount_line.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/content_width.dart';
import '../../../core/widgets/egg_picture.dart';
import '../../../core/widgets/failure_view.dart';
import '../../../core/widgets/row_end.dart';
import '../../../core/widgets/surface_card.dart';
import '../../../core/widgets/text/typography.dart';
import '../riverpod/ledger_actions_provider.dart';
import '../riverpod/party_ledger_provider.dart';
import '../widgets/whats_app_button.dart';

part '../widgets/day_statement.dart';

/// The account of one party's day, ready to send on WhatsApp. Opens after
/// every save, and from any row of the history.
class StatementPage extends ConsumerStatefulWidget {
  const StatementPage({
    required this.partyId,
    required this.entryId,
    required this.isJustSaved,
    super.key,
  });

  final String partyId;
  final String entryId;
  final bool isJustSaved;

  @override
  ConsumerState<StatementPage> createState() => _StatementPageState();
}

class _StatementPageState extends ConsumerState<StatementPage> {
  @override
  void initState() {
    super.initState();
    ref.listenManual(ledgerActionsProvider, (previous, next) {
      switch (next) {
        case AsyncData(value: LedgerAction.entryDeleted):
          Navigator.of(context).pop();
        case AsyncError(:final error):
          context.showFailure(error);
        default:
      }
    });
  }

  Future<void> _delete() async {
    final isConfirmed = await ConfirmDialog.show(
      context,
      title: context.locale.deleteEntryTitle,
      message: context.locale.deleteEntryMessage,
      confirmLabel: context.locale.delete,
    );
    if (!isConfirmed || !mounted) return;
    await ref.read(ledgerActionsProvider.notifier).deleteEntry(widget.entryId);
  }

  void _send(DayStatementEntity statement) {
    final actions = ref.read(ledgerActionsProvider.notifier);
    final message = PartyMessage(
      l10n: context.locale,
      format: context.format,
      shopName: actions.shopName,
    );
    actions.sendMessage(statement.party, message.ofDay(statement));
  }

  @override
  Widget build(BuildContext context) {
    final space = context.dimensions.space;
    final ledger = ref.watch(partyLedgerProvider(widget.partyId));
    final entry = ledger.value?.entryById(widget.entryId);
    final statement = entry == null
        ? null
        : ledger.value?.statementFor(entry.date);

    return Scaffold(
      appBar: AppBar(
        title: HeadingLevel2Text(context.locale.statementTitle),
        actions: [
          if (statement != null) ...[
            IconButton(
              tooltip: context.locale.edit,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => context.openEntryEdit(
                partyId: widget.partyId,
                entryId: widget.entryId,
              ),
            ),
            IconButton(
              tooltip: context.locale.delete,
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
            ),
          ],
        ],
      ),
      body: switch (ledger) {
        AsyncData() when statement != null => SafeArea(
          child: ContentWidth(
            child: ListView(
              padding: EdgeInsets.all(space.s16),
              children: [
                if (widget.isJustSaved) ...[
                  const _SavedBanner(),
                  Gap(space.s12),
                ],
                _DayStatement(statement: statement),
                Gap(space.s24),
                WhatsAppButton(
                  label: context.locale.sendOnWhatsApp,
                  onPressed: () => _send(statement),
                ),
                Gap(space.s12),
                OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(context.locale.done),
                ),
              ],
            ),
          ),
        ),
        AsyncData() => const FailureView(error: BusinessFailure.notFound()),
        AsyncError(:final error) => FailureView(error: error),
        AsyncLoading() => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}
