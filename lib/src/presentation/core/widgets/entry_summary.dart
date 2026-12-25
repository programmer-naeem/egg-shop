import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../../core/extensions/localization.dart';
import '../../../domain/entities/ledger_entry_entity.dart';
import '../../../domain/entities/party_entity.dart';
import '../formatting/value_formatter.dart';
import '../party_type/party_type_ui.dart';
import '../theme/theme.dart';
import 'egg_picture.dart';
import 'row_end.dart';
import 'text/typography.dart';

/// What one ledger entry was, for a row in a list: its picture, a [title],
/// the eggs, and the amounts. [footer] adds a line under them.
class EntrySummary extends StatelessWidget {
  const EntrySummary({
    required this.entry,
    required this.partyType,
    required this.title,
    this.footer,
    super.key,
  });

  final LedgerEntryEntity entry;
  final PartyType partyType;
  final String title;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final space = context.dimensions.space;
    final entry = this.entry;
    final paidLabel = partyType.paidLabel(context.locale);
    final paid = context.format.money(entry.paid);

    return Row(
      children: [
        _EntryPicture(entry: entry),
        Gap(space.s12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BodyStrongText(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (entry is TradeEntity) ...[
                BodySmallText.muted(
                  context.locale.tradeSummary(
                    entry.eggType.title(context.locale),
                    context.format.count(entry.quantity),
                    context.format.money(entry.unitPrice),
                  ),
                ),
              ] else
                BodySmallText.muted(paidLabel),
              ?footer,
            ],
          ),
        ),
        Gap(space.s8),
        RowEnd(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (entry is TradeEntity)
                BodyStrongText(context.format.money(entry.billed)),
              if (entry is PaymentEntity)
                BodyStrongText(paid, color: context.color.status.success)
              else if (entry.paid.isPositive)
                CaptionText(
                  context.locale.labelledAmount(paidLabel, paid),
                  textAlign: TextAlign.end,
                  color: context.color.status.success,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _EntryPicture extends StatelessWidget {
  const _EntryPicture({required this.entry});

  final LedgerEntryEntity entry;

  @override
  Widget build(BuildContext context) {
    final size = context.dimensions.size;
    final entry = this.entry;

    return SizedBox(
      width: size.touch,
      height: size.touch,
      child: Center(
        child: switch (entry) {
          TradeEntity() => EggPicture(
            height: context.dimensions.space.s32,
            type: entry.eggType,
          ),
          PaymentEntity() => CircleAvatar(
            backgroundColor: context.color.status.successTint,
            child: Icon(
              Icons.payments_outlined,
              color: context.color.status.success,
            ),
          ),
        },
      ),
    );
  }
}
