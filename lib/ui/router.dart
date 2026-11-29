import 'package:flutter/material.dart';
import 'package:flutter_it/flutter_it.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

import '../data/models/event.dart';
import '../managers/auth_manager.dart';
import '../managers/event_manager.dart';
import 'screens/about_page.dart';
import 'screens/cart_page.dart';
import 'screens/checkout_page.dart';
import 'screens/error_404.dart';
import 'screens/error_500.dart';
import 'screens/events_page.dart';
import 'screens/home_page.dart';
import 'screens/link_expired_page.dart';
import 'screens/movie_overview.dart';
import 'screens/my_tickets_page.dart';
import 'screens/payment_success_page.dart';
import 'screens/schedule_page.dart';
import 'screens/seat_selection_page.dart';
import 'screens/tickets_page.dart';

/// Every URL in the app. Use these instead of writing paths by hand.
///
/// Navigate with `context.go(...)`, not `push`: on web only `go` updates
/// the address bar, and the browser's back button still works.
abstract final class Routes {
  static const home = '/';
  static const about = '/about';
  static const events = '/events';
  static const schedule = '/schedule';
  static const tickets = '/tickets';
  static const cart = '/cart';
  static const checkout = '/checkout';
  static const paymentSuccess = '/payment-success';
  static const myTickets = '/my-tickets';

  /// Where a confirmation email's sign-in link lands when it can't be used.
  static const linkExpired = '/link-expired';

  /// The success page for one payment. Uses the same `payment_intent`
  /// query parameter Stripe adds when it redirects back to [paymentSuccess].
  static String paymentSuccessFor(String paymentIntentId) =>
      '$paymentSuccess?payment_intent=$paymentIntentId';

  static String movie(String eventId) => '/movies/$eventId';
  static String seats(String eventId) => '/movies/$eventId/seats';
}

final appRouter = GoRouter(
  errorBuilder: (context, state) => const Error404(),
  // Opening the app from a confirmation email's sign-in link goes straight
  // to the user's tickets, or to the expired-link page if the link failed.
  // Any landing URL counts, so links that fall back to the site's root (or
  // older emails pointing at /tickets) still work. Runs once per link.
  redirect: (context, state) =>
      switch (di<AuthManager>().takePendingEmailLink()) {
        EmailLinkResult.none => null,
        EmailLinkResult.signedIn =>
          state.uri.path == Routes.myTickets ? null : Routes.myTickets,
        EmailLinkResult.failed => Routes.linkExpired,
      },
  routes: [
    GoRoute(path: Routes.home, builder: (_, _) => const HomePage()),
    GoRoute(path: Routes.about, builder: (_, _) => const AboutPage()),
    GoRoute(path: Routes.events, builder: (_, _) => const EventsPage()),
    GoRoute(path: Routes.schedule, builder: (_, _) => const SchedulePage()),
    GoRoute(path: Routes.tickets, builder: (_, _) => const TicketsPage()),
    GoRoute(path: Routes.cart, builder: (_, _) => const CartPage()),
    GoRoute(path: Routes.checkout, builder: (_, _) => const CheckoutPage()),
    GoRoute(path: Routes.myTickets, builder: (_, _) => const MyTicketsPage()),
    GoRoute(
      path: Routes.linkExpired,
      builder: (_, _) => const LinkExpiredPage(),
    ),
    GoRoute(
      path: Routes.paymentSuccess,
      builder: (_, state) => PaymentSuccesssPage(
        paymentIntentId: state.uri.queryParameters['payment_intent'],
      ),
    ),
    GoRoute(
      path: '/movies/:eventId',
      builder: (_, state) => _EventRoute(
        state: state,
        builder: (movie) => MovieOverview(movie: movie),
      ),
      routes: [
        GoRoute(
          path: 'seats',
          builder: (_, state) => _EventRoute(
            state: state,
            builder: (movie) => SeatSelectionPage(movie: movie),
          ),
        ),
      ],
    ),
  ],
);

/// Gives a page its [Event] from the `:eventId` in the URL.
///
/// In-app links pass the event they already have as `extra`, so the page
/// shows immediately. Opening the URL directly (or reloading) loses `extra`,
/// so the event is fetched instead.
class _EventRoute extends WatchingWidget {
  const _EventRoute({required this.state, required this.builder});

  final GoRouterState state;
  final Widget Function(Event movie) builder;

  @override
  Widget build(BuildContext context) {
    final eventId = state.pathParameters['eventId']!;
    final passed = state.extra;
    if (passed is Event && passed.id == eventId) return builder(passed);

    final future = createOnce<Future<Event?>>(
      () => di<EventManager>().fetchEvent(eventId),
    );
    final snapshot = watchFuture(
      (Future<Event?> f) => f,
      target: future,
      initialValue: null,
    );

    if (snapshot.hasError) {
      return switch (snapshot.error) {
        // No row with that ID (PGRST116), or the ID isn't a UUID (22P02).
        PostgrestException(code: 'PGRST116' || '22P02') => const Error404(),
        _ => const Error500(),
      };
    }
    final event = snapshot.data;
    if (event == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return builder(event);
  }
}
