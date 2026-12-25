import 'package:egg_shop/src/presentation/core/router/redirect_gate.dart';
import 'package:egg_shop/src/presentation/core/router/routes.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('splash holds every path until startup is done', () {
    expect(RedirectGate.redirect('/home', Routes.splash), '/splash');
    expect(RedirectGate.redirect('/parties/1', Routes.splash), '/splash');
    expect(RedirectGate.redirect('/splash', Routes.splash), isNull);
  });

  test('after startup only splash and the bare path go home', () {
    expect(RedirectGate.redirect('/splash', Routes.home), '/home');
    expect(RedirectGate.redirect('/', Routes.home), '/home');
    expect(RedirectGate.redirect('/home', Routes.home), isNull);
    expect(RedirectGate.redirect('/parties/1/trade', Routes.home), isNull);
  });
}
