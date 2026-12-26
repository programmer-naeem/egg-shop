import 'money.dart';
import 'party_entity.dart';

/// A party with what is due today: one row of the dukan or farm list.
final class PartyAccountEntity {
  const PartyAccountEntity({
    required this.party,
    required this.due,
    required this.lastEntryDate,
  });

  final PartyEntity party;

  /// Negative when the payer is ahead (an advance).
  final Money due;

  /// Null until the first trade or payment.
  final DateTime? lastEntryDate;
}

extension PartyAccounts on List<PartyAccountEntity> {
  /// Everything still to be collected or paid. One party's advance does not
  /// lower what the others owe.
  Money get totalDue {
    return fold(
      Money.zero,
      (total, account) => account.due.isPositive ? total + account.due : total,
    );
  }
}
