part of '../view/ledger_page.dart';

/// Every entry, newest first, down to the due the account started with.
class _LedgerLines extends StatelessWidget {
  const _LedgerLines({required this.ledger});

  final PartyLedgerEntity ledger;

  @override
  Widget build(BuildContext context) {
    final lines = ledger.lines;
    final hasOpeningDue = !ledger.party.openingDue.isZero;
    if (lines.isEmpty && !hasOpeningDue) {
      return SliverToBoxAdapter(
        child: SurfaceCard(child: EmptyView(message: context.locale.noEntries)),
      );
    }

    return SliverList.separated(
      itemCount: lines.length + (hasOpeningDue ? 1 : 0),
      separatorBuilder: (context, index) => Gap(context.dimensions.space.s8),
      itemBuilder: (context, index) {
        if (index == lines.length) return _OpeningDueCard(ledger: ledger);

        return _LedgerLineCard(
          line: lines[lines.length - 1 - index],
          party: ledger.party,
        );
      },
    );
  }
}

class _LedgerLineCard extends StatelessWidget {
  const _LedgerLineCard({required this.line, required this.party});

  final LedgerLine line;
  final PartyEntity party;

  @override
  Widget build(BuildContext context) {
    final entry = line.entry;
    final dueLabel = line.dueAfter.isNegative
        ? context.locale.advance
        : context.locale.dueAfterEntry;

    return SurfaceCard(
      padding: EdgeInsets.all(context.dimensions.space.s12),
      onTap: () => context.openStatement(partyId: party.id, entryId: entry.id),
      child: EntrySummary(
        entry: entry,
        partyType: party.type,
        title: context.format.shortDate(entry.date),
        footer: CaptionText(
          context.locale.labelledAmount(
            dueLabel,
            context.format.money(line.dueAfter),
          ),
        ),
      ),
    );
  }
}

class _OpeningDueCard extends StatelessWidget {
  const _OpeningDueCard({required this.ledger});

  final PartyLedgerEntity ledger;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: Row(
        children: [
          Expanded(child: BodyText(context.locale.openingDue)),
          BodyStrongText(context.format.money(ledger.party.openingDue)),
        ],
      ),
    );
  }
}
