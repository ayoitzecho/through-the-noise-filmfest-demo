/// Picks the Stripe UI for the current platform at compile time:
/// - web: the embedded Payment Element (`flutter_stripe_web`)
/// - Android / iOS: the native PaymentSheet (`flutter_stripe`)
///
/// Both files expose the same two functions, so the rest of the app
/// doesn't care which one it got.
library;

export 'stripe_platform_io.dart'
    if (dart.library.js_interop) 'stripe_platform_web.dart';
