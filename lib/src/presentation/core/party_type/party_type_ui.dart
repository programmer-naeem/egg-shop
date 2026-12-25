import 'package:flutter/material.dart';

import '../../../core/gen/l10n/app_localizations.dart';
import '../../../domain/entities/ledger_entry_entity.dart';
import '../../../domain/entities/money.dart';
import '../../../domain/entities/party_entity.dart';
import '../theme/theme.dart';

/// The words, colour and icon of each side of the business. Both sides run
/// on the same screens; this is everything that tells them apart.
extension PartyTypeUI on PartyType {
  ColorTone tone(BuildContext context) => switch (this) {
    .dukan => context.color.dukan,
    .farm => context.color.farm,
  };

  IconData get icon => switch (this) {
    .dukan => Icons.storefront,
    .farm => Icons.agriculture,
  };

  String title(AppLocalizations l10n) => switch (this) {
    .dukan => l10n.dukan,
    .farm => l10n.farm,
  };

  String addLabel(AppLocalizations l10n) => switch (this) {
    .dukan => l10n.dukanAdd,
    .farm => l10n.farmAdd,
  };

  String editLabel(AppLocalizations l10n) => switch (this) {
    .dukan => l10n.dukanEdit,
    .farm => l10n.farmEdit,
  };

  String nameLabel(AppLocalizations l10n) => switch (this) {
    .dukan => l10n.dukanName,
    .farm => l10n.farmName,
  };

  String searchLabel(AppLocalizations l10n) => switch (this) {
    .dukan => l10n.dukanSearch,
    .farm => l10n.farmSearch,
  };

  String emptyText(AppLocalizations l10n) => switch (this) {
    .dukan => l10n.dukanEmpty,
    .farm => l10n.farmEmpty,
  };

  String chooseLabel(AppLocalizations l10n) => switch (this) {
    .dukan => l10n.dukanChoose,
    .farm => l10n.farmChoose,
  };

  String openingDueLabel(AppLocalizations l10n) => switch (this) {
    .dukan => l10n.dukanOpeningDue,
    .farm => l10n.farmOpeningDue,
  };

  String totalDueLabel(AppLocalizations l10n) => switch (this) {
    .dukan => l10n.dukanTotalDue,
    .farm => l10n.farmTotalDue,
  };

  /// The words over a due. An overpaid account reads as an advance.
  String dueLabel(AppLocalizations l10n, Money due) {
    if (due.isNegative) return l10n.advance;

    return switch (this) {
      .dukan => l10n.dukanDue,
      .farm => l10n.farmDue,
    };
  }

  String tradeAction(AppLocalizations l10n) => switch (this) {
    .dukan => l10n.sellEggs,
    .farm => l10n.buyEggs,
  };

  String paymentAction(AppLocalizations l10n) => switch (this) {
    .dukan => l10n.receivePayment,
    .farm => l10n.makePayment,
  };

  String paidLabel(AppLocalizations l10n) => switch (this) {
    .dukan => l10n.received,
    .farm => l10n.paidOut,
  };

  String paidNowLabel(AppLocalizations l10n) => switch (this) {
    .dukan => l10n.receivedNow,
    .farm => l10n.paidNow,
  };
}

extension EggTypeUI on EggType {
  String title(AppLocalizations l10n) => switch (this) {
    .hen => l10n.eggHen,
    .duck => l10n.eggDuck,
    .other => l10n.eggOther,
  };
}
