part of '../view/party_list_page.dart';

class _PartyAccountCard extends StatelessWidget {
  const _PartyAccountCard({required this.account});

  final PartyAccountEntity account;

  @override
  Widget build(BuildContext context) {
    final party = account.party;
    final due = account.due;
    final dueColor = due.isPositive
        ? context.color.status.danger
        : context.color.status.success;

    return SurfaceCard(
      onTap: () => context.openLedger(party.id),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BodyStrongText(
                  party.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                Gap(context.dimensions.space.s2),
                BodySmallText.muted(party.type.dueLabel(context.locale, due)),
                HeadingLevel2Text(context.format.money(due), color: dueColor),
              ],
            ),
          ),
          Gap(context.dimensions.space.s8),
          ToneButton.compact(
            label: party.type.paymentAction(context.locale),
            tone: party.type.tone(context),
            onPressed: () => context.openPayment(party.id),
          ),
        ],
      ),
    );
  }
}
