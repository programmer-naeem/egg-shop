import 'routes.dart';

/// The router's gating policy. Pure — no `Ref`, no `BuildContext` — so
/// the whole policy is unit-testable in isolation.
abstract final class RedirectGate {
  /// Enforces the [gate] destination for [path], or returns `null` to
  /// allow it.
  ///
  /// Splash is a hard gate: the user stays there until startup is done.
  /// After that only the gate-only routes redirect, so ordinary in-app
  /// navigation is unaffected. Idempotent — never returns the path already
  /// being visited, which is what prevents redirect loops.
  static String? redirect(String path, Routes gate) {
    return switch (gate) {
      .splash => path == Routes.splash.path ? null : Routes.splash.path,
      _ => _isGateOnlyPath(path) ? Routes.home.path : null,
    };
  }

  static bool _isGateOnlyPath(String path) =>
      path == Routes.splash.path || path == '/';
}
