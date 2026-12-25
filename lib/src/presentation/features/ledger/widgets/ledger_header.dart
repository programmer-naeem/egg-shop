part of '../view/ledger_page.dart';

class _LedgerHeader extends ConsumerWidget {
  const _LedgerHeader({required this.ledger});

  final PartyLedgerEntity ledger;

  void _sendDue(BuildContext context, WidgetRef ref) {
    final actions = ref.read(ledgerActionsProvider.notifier);
    final message = PartyMessage(
      l10n: context.locale,
      format: context.format,
      shopName: actions.shopName,
    );
    actions.sendMessage(
      ledger.party,
      message.ofDue(ledger, ref.read(todayProvider)),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final party = ledger.party;
    final due = ledger.due;
    final tone = party.type.tone(context);
    final space = context.dimensions.space;

    return SurfaceCard(
      color: tone.tint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BodyText(party.type.dueLabel(context.locale, due)),
          AmountText(
            context.format.money(due),
            color: due.isPositive
                ? context.color.status.danger
                : context.color.status.success,
          ),
          if (party.note.isNotEmpty) ...[
            Gap(space.s8),
            _PartyDetail(icon: Icons.place_outlined, text: party.note),
          ],
          if (party.hasPhone) ...[
            Gap(space.s8),
            _PartyDetail(
              icon: Icons.phone_outlined,
              text: context.format.digits(party.phone),
            ),
          ],
          Gap(space.s16),
          Row(
            children: [
              Expanded(
                child: WhatsAppButton(
                  label: context.locale.sendDue,
                  onPressed: () => _sendDue(context, ref),
                ),
              ),
              if (party.hasPhone) ...[
                Gap(space.s12),
                IconButton.filled(
                  tooltip: context.locale.call,
                  style: IconButton.styleFrom(
                    backgroundColor: context.color.background.surface,
                    foregroundColor: tone.strong,
                    fixedSize: Size.square(context.dimensions.size.control),
                  ),
                  icon: const Icon(Icons.phone),
                  onPressed: () =>
                      ref.read(ledgerActionsProvider.notifier).callParty(party),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _PartyDetail extends StatelessWidget {
  const _PartyDetail({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: context.dimensions.size.iconMedium),
        Gap(context.dimensions.space.s8),
        Expanded(child: BodySmallText(text)),
      ],
    );
  }
}

enum _PartyMenuItem { edit, delete }

class _PartyMenu extends ConsumerWidget {
  const _PartyMenu({required this.party});

  final PartyEntity party;

  Future<void> _onSelected(
    BuildContext context,
    WidgetRef ref,
    _PartyMenuItem item,
  ) async {
    switch (item) {
      case .edit:
        context.openPartyEdit(party.id);
      case .delete:
        final isConfirmed = await ConfirmDialog.show(
          context,
          title: context.locale.deletePartyTitle(party.name),
          message: context.locale.deletePartyMessage,
          confirmLabel: context.locale.delete,
        );
        if (!isConfirmed || !context.mounted) return;
        await ref.read(ledgerActionsProvider.notifier).deleteParty(party.id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PopupMenuButton<_PartyMenuItem>(
      tooltip: context.locale.more,
      onSelected: (item) => _onSelected(context, ref, item),
      itemBuilder: (context) => [
        PopupMenuItem(
          value: _PartyMenuItem.edit,
          child: Text(party.type.editLabel(context.locale)),
        ),
        PopupMenuItem(
          value: _PartyMenuItem.delete,
          child: Text(context.locale.delete),
        ),
      ],
    );
  }
}
