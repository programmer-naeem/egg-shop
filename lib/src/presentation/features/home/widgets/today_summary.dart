part of '../view/home_page.dart';

class _TodaySummary extends ConsumerWidget {
  const _TodaySummary();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return switch (ref.watch(todayBookProvider)) {
      AsyncData(:final value) => _TodayBook(book: value),
      AsyncError(:final error) => FailureView(
        error: error,
        onRetry: () => ref.invalidate(todayBookProvider),
      ),
      AsyncLoading() => const Center(child: CircularProgressIndicator()),
    };
  }
}

class _TodayBook extends StatelessWidget {
  const _TodayBook({required this.book});

  final DayBookEntity book;

  @override
  Widget build(BuildContext context) {
    final space = context.dimensions.space;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HeadingLevel2Text(context.locale.todayTitle),
        Gap(space.s12),
        SurfaceCard(
          child: Column(
            children: [
              for (final type in PartyType.values) ...[
                _DayTotalsRow(type: type, totals: book.totalsFor(type)),
                if (type != PartyType.values.last) Divider(height: space.s24),
              ],
            ],
          ),
        ),
        Gap(space.s12),
        if (book.lines.isEmpty)
          SurfaceCard(child: EmptyView(message: context.locale.todayEmpty))
        else
          SurfaceCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final line in book.lines) _DayBookRow(line: line),
              ],
            ),
          ),
      ],
    );
  }
}

class _DayTotalsRow extends StatelessWidget {
  const _DayTotalsRow({required this.type, required this.totals});

  final PartyType type;
  final DayTotals totals;

  @override
  Widget build(BuildContext context) {
    final eggs = context.locale.eggCount(context.format.count(totals.eggs));

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(type.icon, color: type.tone(context).strong),
        Gap(context.dimensions.space.s12),
        Expanded(
          child: _Figure(
            label: type.tradeAction(context.locale),
            value: eggs,
            note: context.format.money(totals.billed),
          ),
        ),
        Expanded(
          child: _Figure(
            label: type.paidLabel(context.locale),
            value: context.format.money(totals.paid),
          ),
        ),
      ],
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.label, required this.value, this.note});

  final String label;
  final String value;
  final String? note;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BodySmallText.muted(label),
        BodyStrongText(value),
        if (note case final note?) BodySmallText(note),
      ],
    );
  }
}

class _DayBookRow extends StatelessWidget {
  const _DayBookRow({required this.line});

  final DayBookLine line;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () =>
          context.openStatement(partyId: line.party.id, entryId: line.entry.id),
      child: Padding(
        padding: EdgeInsets.all(context.dimensions.space.s12),
        child: EntrySummary(
          entry: line.entry,
          partyType: line.party.type,
          title: line.party.name,
        ),
      ),
    );
  }
}
