import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_it/flutter_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/services/turnstile_service.dart';

/// Thrown when the user can't be signed in. [message] is safe to show.
class SignInException implements Exception {
  const SignInException(this.message, [this.cause]);

  final String message;
  final Object? cause;

  @override
  String toString() => message;
}

/// Anonymous, captcha-protected sign-in.
///
/// Sign-in starts in the background when the app loads
/// ([signInInBackground]) and its failure is only logged. Features that
/// need a user call [ensureSignedIn], which retries and throws a
/// [SignInException] the UI can show.
class AuthManager {
  AuthManager({GoTrueClient? auth, TurnstileService? turnstile})
    : _auth = auth ?? di<GoTrueClient>(),
      _turnstile = turnstile ?? di<TurnstileService>();

  final GoTrueClient _auth;
  final TurnstileService _turnstile;

  /// The sign-in currently running, shared by everyone who asks.
  Future<void>? _inFlight;

  /// Supabase restores a saved session on startup, so a returning visitor
  /// is already signed in and needs no captcha.
  bool get isSignedIn => _auth.currentSession != null;

  /// Starts signing in without blocking the UI. Errors are logged only;
  /// they surface later through [ensureSignedIn].
  void signInInBackground() {
    unawaited(
      ensureSignedIn().catchError((Object e) {
        debugPrint('Background anonymous sign-in failed: $e');
      }),
    );
  }

  /// Completes once a user is signed in. Joins a sign-in already running
  /// (such as the background one), or starts a new attempt if none is.
  Future<void> ensureSignedIn() {
    if (isSignedIn) return Future.value();
    return _inFlight ??= _signIn().whenComplete(() => _inFlight = null);
  }

  Future<void> _signIn() async {
    final String captchaToken;
    try {
      captchaToken = await _turnstile.getToken();
    } catch (e) {
      throw SignInException(
        "We couldn't verify you're human. Please try again.",
        e,
      );
    }

    try {
      await _auth.signInAnonymously(captchaToken: captchaToken);
    } on AuthException catch (e) {
      throw SignInException("We couldn't sign you in: ${e.message}", e);
    } catch (e) {
      throw SignInException(
        "We couldn't sign you in. Check your connection and try again.",
        e,
      );
    }
  }
}
