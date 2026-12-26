import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// The user closed Google's screen, or permission was not given.
class GoogleAccessException implements Exception {
  const GoogleAccessException({required this.isCancelled});

  final bool isCancelled;

  @override
  String toString() => 'GoogleAccessException(isCancelled: $isCancelled)';
}

/// Gets permission to keep the app's own file in the user's Google Drive.
abstract interface class GoogleAuthService {
  bool get isSupported;

  /// An access token. With [canAskUser] false it answers only from a
  /// permission given earlier. Throws [GoogleAccessException] without one.
  Future<String> accessToken({required bool canAskUser});

  /// Forgets a token that Google refused.
  Future<void> clearAccessToken(String token);

  Future<void> signOut();
}

class DeviceGoogleAuthService implements GoogleAuthService {
  DeviceGoogleAuthService(this.googleSignIn);

  final GoogleSignIn googleSignIn;
  Future<void>? _initialization;

  /// WHY: `drive.file` reaches only files this app made. The owner's other
  /// files stay private, and Google asks for no app review.
  static const _scopes = ['https://www.googleapis.com/auth/drive.file'];

  /// WHY: iOS and web each need a client id of their own before sign-in
  /// works. Add them here when the app ships there.
  @override
  bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  Future<String> accessToken({required bool canAskUser}) async {
    await _initialize();
    final client = googleSignIn.authorizationClient;

    try {
      final authorization =
          await client.authorizationForScopes(_scopes) ??
          (canAskUser ? await client.authorizeScopes(_scopes) : null);
      if (authorization == null) {
        throw const GoogleAccessException(isCancelled: false);
      }

      return authorization.accessToken;
    } on GoogleSignInException catch (e, stackTrace) {
      Error.throwWithStackTrace(
        GoogleAccessException(isCancelled: e.code == .canceled),
        stackTrace,
      );
    }
  }

  @override
  Future<void> clearAccessToken(String token) async {
    await _initialize();
    await googleSignIn.authorizationClient.clearAuthorizationToken(
      accessToken: token,
    );
  }

  @override
  Future<void> signOut() async {
    await _initialize();
    await googleSignIn.signOut();
  }

  Future<void> _initialize() => _initialization ??= googleSignIn.initialize();
}
