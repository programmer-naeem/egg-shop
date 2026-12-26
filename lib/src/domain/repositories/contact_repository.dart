import '../../core/base/result.dart';
import '../../core/base/unit.dart';
import '../failures/business_failure.dart';

abstract interface class ContactRepository {
  /// Opens WhatsApp with [message] typed in, on the chat with [number] when
  /// there is one. Falls back to the phone's share sheet when WhatsApp
  /// cannot open.
  Future<Result<Unit, BusinessFailure>> sendWhatsAppMessage({
    required String? number,
    required String message,
  });

  /// Opens the dialer with [phone] typed in.
  Future<Result<Unit, BusinessFailure>> openDialer(String phone);
}
