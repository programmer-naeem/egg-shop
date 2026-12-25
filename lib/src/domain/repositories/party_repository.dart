import '../../core/base/result.dart';
import '../../core/base/unit.dart';
import '../entities/money.dart';
import '../entities/party_account_entity.dart';
import '../entities/party_entity.dart';
import '../failures/business_failure.dart';

abstract interface class PartyRepository {
  /// The parties of [type] with their due, highest due first. Emits again
  /// after every change.
  Stream<List<PartyAccountEntity>> watchAccounts(PartyType type);

  Future<Result<PartyEntity, BusinessFailure>> getParty(String id);

  /// Adds a party, or changes the one with [id]. Returns its id.
  Future<Result<String, BusinessFailure>> saveParty({
    required String? id,
    required PartyType type,
    required String name,
    required String phone,
    required String note,
    required Money openingDue,
  });

  /// Removes the party and its account from every list and total.
  Future<Result<Unit, BusinessFailure>> deleteParty(String id);
}
