import 'package:egg_shop/src/data/services/contact/contact_service.dart';

/// Remembers what the app handed to other apps.
class FakeContactService implements ContactService {
  final List<Uri> links = [];
  final List<String> sharedTexts = [];
  bool canOpen = true;

  String? get lastMessage => links.last.queryParameters['text'];

  @override
  Future<bool> openLink(Uri link) async {
    if (canOpen) links.add(link);

    return canOpen;
  }

  @override
  Future<void> shareText(String text) async => sharedTexts.add(text);
}
