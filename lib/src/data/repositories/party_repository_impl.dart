import 'package:drift/drift.dart' show Value;

import '../../core/base/result.dart';
import '../../core/base/unit.dart';
import '../../domain/entities/money.dart';
import '../../domain/entities/party_account_entity.dart';
import '../../domain/entities/party_entity.dart';
import '../../domain/failures/business_failure.dart';
import '../../domain/repositories/party_repository.dart';
import '../base/repository.dart';
import '../mappers/party_mapper.dart';
import '../services/database/ledger_database_service.dart';

final class PartyRepositoryImpl extends Repository implements PartyRepository {
  PartyRepositoryImpl({
    required this.database,
    required this.now,
    required this.newId,
    required super.crashReporter,
  });

  final LedgerDatabaseService database;
  final DateTime Function() now;
  final String Function() newId;

  static const _mapper = PartyMapper();

  @override
  Stream<List<PartyAccountEntity>> watchAccounts(PartyType type) {
    return database
        .watchAccounts(type.name)
        .map((rows) => rows.map(_mapper.toAccount).toList());
  }

  @override
  Future<Result<PartyEntity, BusinessFailure>> getParty(String id) async {
    final result = await asyncGuard(() => database.getParty(id));

    return switch (result) {
      Success(data: final row?) => Success(_mapper.toEntity(row)),
      Success() => const Error(BusinessFailure.notFound()),
      Error(:final error) => Error(error),
    };
  }

  @override
  Future<Result<String, BusinessFailure>> saveParty({
    required String? id,
    required PartyType type,
    required String name,
    required String phone,
    required String note,
    required Money openingDue,
  }) {
    return asyncGuard(() async {
      final time = now().millisecondsSinceEpoch;
      final changes = PartiesCompanion(
        name: Value(name),
        phone: Value(phone),
        note: Value(note),
        openingDue: Value(openingDue.paisa),
        updatedAt: Value(time),
      );
      if (id != null) {
        await database.updateParty(id, changes);

        return id;
      }

      final createdId = newId();
      await database.insertParty(
        changes.copyWith(
          id: Value(createdId),
          type: Value(type.name),
          createdAt: Value(time),
        ),
      );

      return createdId;
    });
  }

  @override
  Future<Result<Unit, BusinessFailure>> deleteParty(String id) {
    return asyncGuard(() async {
      final time = now().millisecondsSinceEpoch;
      await database.updateParty(
        id,
        PartiesCompanion(updatedAt: Value(time), deletedAt: Value(time)),
      );

      return Unit.value;
    });
  }
}
