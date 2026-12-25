import 'money.dart';

enum EggType { hen, duck, other }

/// One line in a party's account.
sealed class LedgerEntryEntity {
  const LedgerEntryEntity({
    required this.id,
    required this.partyId,
    required this.date,
    required this.createdAt,
  });

  final String id;
  final String partyId;

  /// The business day, with no time of day.
  final DateTime date;
  final DateTime createdAt;

  /// What this entry adds to the due.
  Money get billed;

  /// What this entry takes off the due.
  Money get paid;

  Money get dueChange => billed - paid;
}

/// Eggs that changed hands: sold to a dukan, or bought from a farm.
final class TradeEntity extends LedgerEntryEntity {
  const TradeEntity({
    required super.id,
    required super.partyId,
    required super.date,
    required super.createdAt,
    required this.eggType,
    required this.quantity,
    required this.unitPrice,
    required this.paid,
  });

  final EggType eggType;
  final int quantity;
  final Money unitPrice;

  @override
  final Money paid;

  @override
  Money get billed => unitPrice * quantity;
}

/// Money that changed hands without eggs.
final class PaymentEntity extends LedgerEntryEntity {
  const PaymentEntity({
    required super.id,
    required super.partyId,
    required super.date,
    required super.createdAt,
    required this.paid,
  });

  @override
  final Money paid;

  @override
  Money get billed => Money.zero;
}
