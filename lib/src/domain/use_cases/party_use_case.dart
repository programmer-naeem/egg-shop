import '../../core/base/result.dart';
import '../../core/base/unit.dart';
import '../entities/money.dart';
import '../entities/party_account_entity.dart';
import '../entities/party_entity.dart';
import '../failures/business_failure.dart';
import '../repositories/party_repository.dart';

final class WatchPartyAccountsUseCase {
  WatchPartyAccountsUseCase(this.repository);

  final PartyRepository repository;

  Stream<List<PartyAccountEntity>> call(PartyType type) {
    return repository.watchAccounts(type);
  }
}

final class GetPartyUseCase {
  GetPartyUseCase(this.repository);

  final PartyRepository repository;

  Future<Result<PartyEntity, BusinessFailure>> call(String id) {
    return repository.getParty(id);
  }
}

final class SavePartyUseCase {
  SavePartyUseCase(this.repository);

  final PartyRepository repository;

  Future<Result<String, BusinessFailure>> call({
    required String? id,
    required PartyType type,
    required String name,
    required String phone,
    required String note,
    required Money openingDue,
  }) async {
    final trimmedName = name.trim();
    final trimmedPhone = phone.trim();
    final isPhoneUsable =
        trimmedPhone.isEmpty || PhoneNumber.isValid(trimmedPhone);
    if (trimmedName.isEmpty || !isPhoneUsable || openingDue.isNegative) {
      return const Error(BusinessFailure.invalidInput());
    }

    return repository.saveParty(
      id: id,
      type: type,
      name: trimmedName,
      phone: trimmedPhone,
      note: note.trim(),
      openingDue: openingDue,
    );
  }
}

final class DeletePartyUseCase {
  DeletePartyUseCase(this.repository);

  final PartyRepository repository;

  Future<Result<Unit, BusinessFailure>> call(String id) {
    return repository.deleteParty(id);
  }
}
