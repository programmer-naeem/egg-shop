import 'package:egg_shop/src/data/repositories/contact_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../core/base/fake_crash_reporter.dart';
import '../../support/fake_contact_service.dart';

void main() {
  late FakeContactService service;
  late ContactRepositoryImpl repository;

  setUp(() {
    service = FakeContactService();
    repository = ContactRepositoryImpl(
      service: service,
      crashReporter: FakeCrashReporter(),
    );
  });

  test('opens the chat with the number, the message whole', () async {
    await repository.sendWhatsAppMessage(
      number: '8801712345678',
      message: '*বাকি*: ৳৫০ & ১০%\nধন্যবাদ + শুভ',
    );

    final link = service.links.single;
    expect(link.host, 'wa.me');
    expect(link.path, '/8801712345678');
    expect(link.toString(), isNot(contains('+')));
    expect(service.lastMessage, '*বাকি*: ৳৫০ & ১০%\nধন্যবাদ + শুভ');
  });

  test('without a number WhatsApp asks whom to send to', () async {
    await repository.sendWhatsAppMessage(number: null, message: 'x');

    expect(service.links.single.toString(), 'https://wa.me/?text=x');
  });

  test('falls back to the share sheet when WhatsApp cannot open', () async {
    service.canOpen = false;

    await repository.sendWhatsAppMessage(number: null, message: 'হিসাব');

    expect(service.sharedTexts, ['হিসাব']);
  });
}
