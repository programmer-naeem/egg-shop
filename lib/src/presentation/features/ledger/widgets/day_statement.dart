part of '../view/statement_page.dart';

class _SavedBanner extends StatelessWidget {
  const _SavedBanner();

  @override
  Widget build(BuildContext context) {
    final color = context.color.status.success;

    return SurfaceCard(
      color: context.color.status.successTint,
      padding: EdgeInsets.all(context.dimensions.space.s12),
      child: Row(
        children: [
          Icon(Icons.check_circle, color: color),
          Gap(context.dimensions.space.s12),
          Expanded(child: BodyStrongText(context.locale.saved, color: color)),
        ],
      ),
    );
  }
}

/// The same lines the WhatsApp message carries, so the user sees what the
/// other side will read.
class _DayStatement extends StatelessWidget {
  const _DayStatement({required this.statement});

  final DayStatementEntity statement;

  @override
  Widget build(BuildContext context) {
    final locale = context.locale;
    final party = statement.party;
    final space = context.dimensions.space;

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HeadingLevel2Text(party.name),
          BodySmallText.muted(context.format.date(statement.date)),
          Divider(height: space.s24),
          for (final trade in statement.trades) _TradeLine(trade: trade),
          _DueLine(label: locale.previousDue, due: statement.dueBefore),
          _StatementLine(
            label: party.type.paidLabel(locale),
            value: context.format.money(statement.paid),
            color: context.color.status.success,
          ),
          if (statement.hasLaterEntries)
            _DueLine(label: locale.dueAfterDay, due: statement.dueAfter),
          Divider(height: space.s24),
          _CurrentDue(due: statement.currentDue),
        ],
      ),
    );
  }
}

class _TradeLine extends StatelessWidget {
  const _TradeLine({required this.trade});

  final TradeEntity trade;

  @override
  Widget build(BuildContext context) {
    final space = context.dimensions.space;

    return Padding(
      padding: EdgeInsets.only(bottom: space.s12),
      child: Row(
        children: [
          EggPicture(height: space.s32, type: trade.eggType),
          Gap(space.s12),
          Expanded(
            child: BodyText(
              context.locale.tradeSummary(
                trade.eggType.title(context.locale),
                context.format.count(trade.quantity),
                context.format.money(trade.unitPrice),
              ),
            ),
          ),
          Gap(space.s8),
          RowEnd(
            child: BodyStrongText(
              context.format.money(trade.billed),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}

class _DueLine extends StatelessWidget {
  const _DueLine({required this.label, required this.due});

  final String label;
  final Money due;

  @override
  Widget build(BuildContext context) {
    return _StatementLine(
      label: due.isNegative ? context.locale.advance : label,
      value: context.format.money(due),
    );
  }
}

class _StatementLine extends StatelessWidget {
  const _StatementLine({required this.label, required this.value, this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: context.dimensions.space.s4),
      child: AmountLine(
        label: BodyText(label),
        amount: BodyStrongText(value, color: color),
      ),
    );
  }
}

class _CurrentDue extends StatelessWidget {
  const _CurrentDue({required this.due});

  final Money due;

  @override
  Widget build(BuildContext context) {
    final label = due.isNegative
        ? context.locale.advance
        : context.locale.dueNow;

    return AmountLine(
      label: HeadingLevel2Text(label),
      amount: AmountText(
        context.format.money(due),
        color: due.isPositive
            ? context.color.status.danger
            : context.color.status.success,
      ),
    );
  }
}
