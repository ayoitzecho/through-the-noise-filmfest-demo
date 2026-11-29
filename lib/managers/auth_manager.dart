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

/// What happened to the sign-in link (from the order confirmation email)
/// the app was opened with, if any.
enum EmailLinkResult {
  /// The app wasn't opened from a sign-in link.
  none,

  /// The link signed the user in to the account that owns their order.
  signedIn,

  /// The link was expired, already used, or otherwise rejected.
  failed,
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

  EmailLinkResult _emailLink = EmailLinkResult.none;
  bool _emailLinkPending = false;

  /// The result of the sign-in link the app was opened with. Stays set for
  /// the whole visit, so pages can tell the user came from their email.
  EmailLinkResult get emailLinkResult => _emailLink;

  /// Records what the sign-in link in [launchUri] did. Call once at startup,
  /// after `Supabase.initialize` (which signs in from the link, or rejects
  /// it), with the URL the app was opened at *before* that call: Supabase
  /// strips the sign-in details from the address bar once it has used them.
  void recordLaunchLink(Uri launchUri) {
    final params = {
      ...launchUri.queryParameters,
      // Supabase returns implicit-flow tokens and errors in the fragment.
      ...Uri.splitQueryString(launchUri.fragment),
    };
    final isError =
        params.containsKey('error') || params.containsKey('error_code');
    final isSignIn =
        params.containsKey('access_token') || params.containsKey('code');
    if (!isError && !isSignIn) return;

    // A good link leaves a signed-in, non-anonymous user behind. If the link
    // failed, Supabase keeps whatever session was there before (often the
    // anonymous checkout session), which doesn't count.
    final user = _auth.currentUser;
    _emailLink = !isError && user != null && !user.isAnonymous
        ? EmailLinkResult.signedIn
        : EmailLinkResult.failed;
    _emailLinkPending = true;
  }

  /// The link result the app hasn't routed yet, then [EmailLinkResult.none]
  /// on every later call. The router uses it to send the user to their
  /// tickets (or the expired-link page) exactly once.
  EmailLinkResult takePendingEmailLink() {
    if (!_emailLinkPending) return EmailLinkResult.none;
    _emailLinkPending = false;
    return _emailLink;
  }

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
