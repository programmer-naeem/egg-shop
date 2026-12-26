part of '../view/home_page.dart';

/// The four things done all day. Each asks for the party, then opens the
/// form.
class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    final gap = Gap(context.dimensions.space.s12);

    return Column(
      children: [
        const _QuickActionPair(type: PartyType.dukan),
        gap,
        const _QuickActionPair(type: PartyType.farm),
      ],
    );
  }
}

class _QuickActionPair extends StatelessWidget {
  const _QuickActionPair({required this.type});

  final PartyType type;

  Future<void> _choose(
    BuildContext context,
    void Function(BuildContext context, String partyId) open,
  ) async {
    final partyId = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      builder: (context) => _PartyPicker(type: type),
    );
    if (partyId == null || !context.mounted) return;
    open(context, partyId);
  }

  @override
  Widget build(BuildContext context) {
    final tone = type.tone(context);

    return Row(
      children: [
        Expanded(
          child: ToneButton(
            label: type.tradeAction(context.locale),
            icon: Icons.egg_outlined,
            tone: tone,
            onPressed: () => _choose(
              context,
              (context, partyId) => context.openTrade(partyId),
            ),
          ),
        ),
        Gap(context.dimensions.space.s12),
        Expanded(
          child: ToneButton.tinted(
            label: type.paymentAction(context.locale),
            icon: Icons.payments_outlined,
            tone: tone,
            onPressed: () => _choose(
              context,
              (context, partyId) => context.openPayment(partyId),
            ),
          ),
        ),
      ],
    );
  }
}
