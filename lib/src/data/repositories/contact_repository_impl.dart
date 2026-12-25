import '../../core/base/result.dart';
import '../../core/base/unit.dart';
import '../../domain/failures/business_failure.dart';
import '../../domain/repositories/contact_repository.dart';
import '../base/repository.dart';
import '../services/contact/contact_service.dart';

final class ContactRepositoryImpl extends Repository
    implements ContactRepository {
  ContactRepositoryImpl({required this.service, required super.crashReporter});

  final ContactService service;

  @override
  Future<Result<Unit, BusinessFailure>> sendWhatsAppMessage({
    required String? number,
    required String message,
  }) {
    return asyncGuard(() async {
      // WHY: encodeComponent, not queryParameters, which writes a space as
      // "+", and WhatsApp shows the "+".
      final link = Uri.parse(
        'https://wa.me/${number ?? ''}?text=${Uri.encodeComponent(message)}',
      );
      if (!await service.openLink(link)) await service.shareText(message);

      return Unit.value;
    });
  }

  @override
  Future<Result<Unit, BusinessFailure>> openDialer(String phone) async {
    final result = await asyncGuard(
      () => service.openLink(Uri(scheme: 'tel', path: phone)),
    );

    return switch (result) {
      Success(data: true) => const Success(Unit.value),
      Success() => const Error(BusinessFailure.unexpected()),
      Error(:final error) => Error(error),
    };
  }
}
