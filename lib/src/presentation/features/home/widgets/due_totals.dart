part of '../view/home_page.dart';

/// What the dukans owe the shop, beside what the shop owes the farms.
class _DueTotals extends StatelessWidget {
  const _DueTotals();

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Expanded(
            child: _DueTotalCard(type: PartyType.dukan, route: Routes.dukans),
          ),
          Gap(context.dimensions.space.s12),
          const Expanded(
            child: _DueTotalCard(type: PartyType.farm, route: Routes.farms),
          ),
        ],
      ),
    );
  }
}

class _DueTotalCard extends ConsumerWidget {
  const _DueTotalCard({required this.type, required this.route});

  final PartyType type;
  final Routes route;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tone = type.tone(context);
    final accounts = ref.watch(homeAccountsProvider(type)).value;
    final total = accounts?.totalDue ?? Money.zero;

    return SurfaceCard(
      color: tone.tint,
      onTap: () => context.goNamed(route.name),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(type.icon, color: tone.strong),
          Gap(context.dimensions.space.s8),
          BodySmallText(type.totalDueLabel(context.locale)),
          const Spacer(),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: HeadingLevel1Text(
              context.format.money(total),
              maxLines: 1,
              color: tone.strong,
            ),
          ),
        ],
      ),
    );
  }
}
