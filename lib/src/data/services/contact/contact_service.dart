import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// Hands text and numbers to the phone's other apps.
abstract interface class ContactService {
  /// False when no app could open the link.
  Future<bool> openLink(Uri link);

  Future<void> shareText(String text);
}

class DeviceContactService implements ContactService {
  const DeviceContactService();

  @override
  Future<bool> openLink(Uri link) {
    return launchUrl(link, mode: LaunchMode.externalApplication);
  }

  @override
  Future<void> shareText(String text) {
    return SharePlus.instance.share(ShareParams(text: text));
  }
}
