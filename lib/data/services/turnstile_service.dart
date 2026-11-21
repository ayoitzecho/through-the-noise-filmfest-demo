import 'package:cloudflare_turnstile/cloudflare_turnstile.dart';

/// Gets Cloudflare Turnstile tokens without showing a widget.
///
/// The site key comes from `--dart-define=TURNSTILE_SITE_KEY=...`. Without
/// it, Cloudflare's invisible test key is used, which always passes and only
/// works with a Supabase project whose captcha secret is the matching test
/// secret (or that has captcha protection turned off).
final class TurnstileService {
  TurnstileService({String? siteKey})
    : siteKey =
          siteKey ??
          const String.fromEnvironment(
            'TURNSTILE_SITE_KEY',
            defaultValue: testInvisibleSiteKey,
          );

  /// Cloudflare's "always passes, invisible" test key.
  static const testInvisibleSiteKey = '1x00000000000000000000BB';

  final String siteKey;

  /// Runs a challenge and returns a fresh, single-use token.
  ///
  /// Throws [TurnstileException] if the challenge fails, or a
  /// [TimeoutException] if it doesn't finish within [timeout].
  Future<String> getToken({
    Duration timeout = const Duration(seconds: 20),
  }) async {
    // A token can be redeemed once, so each request gets its own widget.
    final turnstile = CloudflareTurnstile.invisible(siteKey: siteKey);
    try {
      // getToken() must be called straight away: the package's error and
      // expiry callbacks assume a request is already pending.
      final token = await turnstile.getToken().timeout(timeout);
      if (token == null || token.isEmpty) {
        throw const FormatException('Turnstile returned an empty token.');
      }
      return token;
    } finally {
      await turnstile.dispose();
    }
  }
}
