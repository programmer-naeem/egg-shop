import 'package:egg_shop/main.dart';
import 'package:egg_shop/src/core/di/dependency_injection.dart';
import 'package:egg_shop/src/presentation/core/widgets/labelled_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_contact_service.dart';
import '../support/test_books.dart';

/// The owner's day, through the real app: real screens, router, rules and
/// SQLite. Only the phone's other apps and the clock are stand-ins.
void main() {
  late FakeContactService contact;

  Future<void> openApp(
    WidgetTester tester, {
    Size screen = const Size(360, 740),
    double textScale = 1,
  }) async {
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    tester.view.physicalSize = screen * 3;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    contact = FakeContactService();
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          ledgerDatabaseServiceProvider.overrideWith((ref) {
            final database = memoryDatabase();
            ref.onDispose(database.close);

            return database;
          }),
          contactServiceProvider.overrideWithValue(contact),
          clockProvider.overrideWithValue(() => DateTime(2026, 12, 25, 9)),
        ],
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.descendant(
    of: find
        .ancestor(of: find.text(label), matching: find.byType(LabelledField))
        .first,
    matching: find.byType(TextFormField),
  );

  Future<void> tapOn(WidgetTester tester, Finder finder) async {
    // A list does not build what is far below the screen.
    if (finder.evaluate().isEmpty) {
      final list = find.byType(Scrollable).hitTestable().last;
      await tester.scrollUntilVisible(finder, 200, scrollable: list);
    }
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> addDukan(WidgetTester tester) async {
    await tapOn(tester, find.text('দোকান').last);
    await tapOn(tester, find.text('নতুন দোকান'));
    await tester.enterText(field('দোকানের নাম'), 'রহিম স্টোর');
    await tester.enterText(field('হোয়াটসঅ্যাপ নম্বর'), '01712345678');
    await tester.enterText(field('আগের বাকি (দোকানের কাছে পাবেন)'), '2000');
    await tapOn(tester, find.text('সেভ করুন'));
  }

  testWidgets('add a dukan, sell to it, and send the account on WhatsApp', (
    tester,
  ) async {
    await openApp(tester);
    await addDukan(tester);
    expect(find.text('শুরুর বাকি'), findsOneWidget);

    await tapOn(tester, find.text('ডিম বিক্রি'));
    await tester.enterText(field('কয়টি ডিম?'), '500');
    await tester.enterText(field('একটির দাম'), '11.5');
    await tester.enterText(field('কত টাকা পেলেন?'), '3000');
    await tester.pumpAndSettle();
    expect(find.text('৳৫,৭৫০'), findsOneWidget);
    expect(find.text('৳৪,৭৫০'), findsOneWidget);
    await tapOn(tester, find.text('সেভ করুন'));

    expect(find.text('হিসাব লেখা হয়েছে'), findsOneWidget);
    await tapOn(tester, find.text('হোয়াটসঅ্যাপে পাঠান'));
    expect(contact.links.single.path, '/8801712345678');
    expect(contact.lastMessage, contains('৫০০টি × ৳১১.৫০ = ৳৫,৭৫০'));
    expect(contact.lastMessage, endsWith('*এখন মোট বাকি: ৳৪,৭৫০*'));
  });

  testWidgets('take a payment from the list, change it, then delete it', (
    tester,
  ) async {
    await openApp(tester);
    await addDukan(tester);
    await tapOn(tester, find.byType(BackButton));

    await tapOn(tester, find.text('টাকা নিন'));
    await tapOn(tester, find.textContaining('পুরো বাকি'));
    await tapOn(tester, find.text('সেভ করুন'));
    expect(find.text('৳০'), findsOneWidget);

    await tapOn(tester, find.byTooltip('বদলান'));
    await tester.enterText(field('কত টাকা পেলেন?'), '500');
    await tapOn(tester, find.text('সেভ করুন'));
    expect(find.text('৳১,৫০০'), findsOneWidget);

    await tapOn(tester, find.byTooltip('মুছে ফেলুন'));
    await tapOn(tester, find.text('মুছে ফেলুন').last);
    expect(find.text('৳২,০০০'), findsWidgets);
    expect(find.text('৳১,৫০০'), findsNothing);
  });

  testWidgets('a sale cannot be saved without eggs or a price', (tester) async {
    await openApp(tester);
    await addDukan(tester);
    await tapOn(tester, find.text('ডিম বিক্রি'));
    await tapOn(tester, find.text('সেভ করুন'));

    expect(find.text('কয়টি ডিম লিখুন'), findsOneWidget);
    expect(find.text('এটি লিখতে হবে'), findsOneWidget);
  });

  testWidgets('every page fits a small phone set to large text', (
    tester,
  ) async {
    // An overflow on any page fails the test by itself.
    await openApp(tester, screen: const Size(320, 568), textScale: 1.5);
    await addDukan(tester);
    await tapOn(tester, find.text('ডিম বিক্রি'));
    await tester.enterText(field('কয়টি ডিম?'), '1234567');
    await tester.enterText(field('একটির দাম'), '99.99');
    await tapOn(tester, find.text('সেভ করুন'));
    await tapOn(tester, find.text('ঠিক আছে'));
    await tapOn(tester, find.text('টাকা নিন'));
    await tapOn(tester, find.byType(BackButton));
    await tapOn(tester, find.byType(BackButton));
    await tapOn(tester, find.text('সেটিংস'));
    await tapOn(tester, find.text('হোম'));
    await tapOn(tester, find.text('টাকা নিন'));

    expect(find.text('কোন দোকান?'), findsOneWidget);
  });
}
