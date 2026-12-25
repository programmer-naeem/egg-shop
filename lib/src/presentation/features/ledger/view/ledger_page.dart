import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';

import '../../../../core/extensions/localization.dart';
import '../../../../domain/entities/party_entity.dart';
import '../../../../domain/entities/party_ledger_entity.dart';
import '../../../../domain/failures/business_failure.dart';
import '../../../core/application_state/today_provider/today_provider.dart';
import '../../../core/failure/failure_snack_bar.dart';
import '../../../core/formatting/value_formatter.dart';
import '../../../core/message/party_message.dart';
import '../../../core/party_type/party_type_ui.dart';
import '../../../core/router/party_navigation.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/amount_line.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/content_width.dart';
import '../../../core/widgets/empty_view.dart';
import '../../../core/widgets/entry_summary.dart';
import '../../../core/widgets/failure_view.dart';
import '../../../core/widgets/surface_card.dart';
import '../../../core/widgets/text/typography.dart';
import '../../../core/widgets/tone_button.dart';
import '../riverpod/ledger_actions_provider.dart';
import '../riverpod/party_ledger_provider.dart';
import '../widgets/whats_app_button.dart';

part '../widgets/ledger_header.dart';
part '../widgets/ledger_lines.dart';

/// One dukan's or farm's account: what is due, and every entry behind it.
class LedgerPage extends ConsumerStatefulWidget {
  const LedgerPage({required this.partyId, super.key});

  final String partyId;

  @override
  ConsumerState<LedgerPage> createState() => _LedgerPageState();
}

class _LedgerPageState extends ConsumerState<LedgerPage> {
  @override
  void initState() {
    super.initState();
    ref.listenManual(ledgerActionsProvider, (previous, next) {
      switch (next) {
        case AsyncData(value: LedgerAction.partyDeleted):
          Navigator.of(context).pop();
        // WHY: the statement page shares this notifier while it is on top,
        // and shows its own failures.
        case AsyncError(:final error)
            when ModalRoute.of(context)?.isCurrent ?? false:
          context.showFailure(error);
        default:
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = partyLedgerProvider(widget.partyId);

    return switch (ref.watch(provider)) {
      AsyncData(value: final ledger?) => _Ledger(ledger: ledger),
      AsyncData() => Scaffold(
        appBar: AppBar(),
        body: const FailureView(error: BusinessFailure.notFound()),
      ),
      AsyncError(:final error) => Scaffold(
        appBar: AppBar(),
        body: FailureView(
          error: error,
          onRetry: () => ref.invalidate(provider),
        ),
      ),
      AsyncLoading() => const Scaffold(),
    };
  }
}

class _Ledger extends StatelessWidget {
  const _Ledger({required this.ledger});

  final PartyLedgerEntity ledger;

  @override
  Widget build(BuildContext context) {
    final party = ledger.party;
    final space = context.dimensions.space;

    return Scaffold(
      appBar: AppBar(
        title: HeadingLevel2Text(
          party.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [_PartyMenu(party: party)],
      ),
      body: ContentWidth(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: space.s16),
              sliver: SliverList.list(
                children: [
                  _LedgerHeader(ledger: ledger),
                  Gap(space.s24),
                  HeadingLevel2Text(context.locale.allEntries),
                  Gap(space.s12),
                ],
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                space.s16,
                context.dimensions.layout.none,
                space.s16,
                space.s16,
              ),
              sliver: _LedgerLines(ledger: ledger),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _LedgerButtons(party: party),
    );
  }
}

/// The two things done from an account, always within reach of the thumb.
class _LedgerButtons extends StatelessWidget {
  const _LedgerButtons({required this.party});

  final PartyEntity party;

  @override
  Widget build(BuildContext context) {
    final tone = party.type.tone(context);
    final space = context.dimensions.space;

    return ColoredBox(
      color: context.color.background.surface,
      child: SafeArea(
        child: ContentWidth(
          child: Padding(
            padding: EdgeInsets.all(space.s12),
            child: Row(
              children: [
                Expanded(
                  child: ToneButton(
                    label: party.type.tradeAction(context.locale),
                    icon: Icons.egg_outlined,
                    tone: tone,
                    onPressed: () => context.openTrade(party.id),
                  ),
                ),
                Gap(space.s12),
                Expanded(
                  child: ToneButton.tinted(
                    label: party.type.paymentAction(context.locale),
                    icon: Icons.payments_outlined,
                    tone: tone,
                    onPressed: () => context.openPayment(party.id),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
