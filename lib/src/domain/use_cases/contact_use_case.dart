import '../../core/base/result.dart';
import '../../core/base/unit.dart';
import '../entities/party_entity.dart';
import '../failures/business_failure.dart';
import '../repositories/contact_repository.dart';

final class SendWhatsAppMessageUseCase {
  SendWhatsAppMessageUseCase(this.repository);

  final ContactRepository repository;

  Future<Result<Unit, BusinessFailure>> call({
    required PartyEntity party,
    required String message,
  }) {
    return repository.sendWhatsAppMessage(
      number: party.whatsAppNumber,
      message: message,
    );
  }
}

final class CallPartyUseCase {
  CallPartyUseCase(this.repository);

  final ContactRepository repository;

  Future<Result<Unit, BusinessFailure>> call(PartyEntity party) async {
    final number = party.whatsAppNumber;
    if (number == null) return const Error(BusinessFailure.invalidInput());

    return repository.openDialer('+$number');
  }
}
