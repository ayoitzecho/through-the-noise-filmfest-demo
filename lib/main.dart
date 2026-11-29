import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:get_it/get_it.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:through_the_noise_demo/data/repos/event_repository.dart';
import 'package:through_the_noise_demo/data/repos/supabase_event_repository.dart';
import 'package:through_the_noise_demo/data/services/supabase_api_calls.dart';
import 'package:through_the_noise_demo/data/services/supabase_storage_calls.dart';
import 'package:through_the_noise_demo/data/services/turnstile_service.dart';
import 'package:through_the_noise_demo/data/repos/cart_repository.dart';
import 'package:through_the_noise_demo/data/repos/supabase_cart_repository.dart';
import 'package:through_the_noise_demo/managers/auth_manager.dart';
import 'package:through_the_noise_demo/data/services/stripe/stripe_service.dart';
import 'package:through_the_noise_demo/managers/cart_manager.dart';
import 'package:through_the_noise_demo/managers/checkout_manager.dart';
import 'package:through_the_noise_demo/managers/event_manager.dart';
import 'package:through_the_noise_demo/managers/my_tickets_manager.dart';
import 'package:through_the_noise_demo/data/repos/order_repository.dart';
import 'package:through_the_noise_demo/data/repos/supabase_order_repository.dart';
import 'package:through_the_noise_demo/ui/router.dart';
import 'package:through_the_noise_demo/ui/theme/festival_colors.dart';

final getIt = GetIt.instance;
final theme = ThemeData(
  // This is the theme of your application.
  //
  // TRY THIS: Try running your application with "flutter run". You'll see
  // the application has a purple toolbar. Then, without quitting the app,
  // try changing the seedColor in the colorScheme below to Colors.green
  // and then invoke "hot reload" (save your changes or press the "hot
  // reload" button in a Flutter-supported IDE, or press "r" if you used
  // the command line to start the app).
  //
  // Notice that the counter didn't reset back to zero; the application
  // state is not lost during the reload. To reset the state, use hot
  // restart instead.
  //
  // This works for code too, not just values: Most code changes can be
  // tested with just a hot reload.
  colorScheme: .dark(
    primary: Colors.white,
    secondary: Color(0xFFE03C31),
    tertiary: Color(0xFF75787B),
    surface: Color(0xFF2D2926),
    surfaceContainer: Color(0xFF1C1F2A),
  ),
  extensions: const [FestivalColors.standard],
  textTheme: TextTheme(
    displayLarge: GoogleFonts.bebasNeue(),
    displayMedium: GoogleFonts.bebasNeue(),
    displaySmall: GoogleFonts.bebasNeue(),
    headlineLarge: GoogleFonts.bebasNeue(),
    headlineMedium: GoogleFonts.bebasNeue(),
    headlineSmall: GoogleFonts.bebasNeue(),
    titleLarge: GoogleFonts.inter(),
    titleMedium: GoogleFonts.inter(),
    titleSmall: GoogleFonts.inter(),
    labelLarge: GoogleFonts.inter(),
    labelMedium: GoogleFonts.inter(),
    labelSmall: GoogleFonts.inter(),
    bodyLarge: GoogleFonts.inter(),
    bodyMedium: GoogleFonts.inter(),
    bodySmall: GoogleFonts.inter(),
  ),
);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // URLs like /about instead of /#/about. Production hosting must serve
  // index.html for every path.
  usePathUrlStrategy();

  await dotenv.load();

  // The URL the app was opened at. Supabase signs in from an emailed link
  // during initialize and then clears the link from the address bar, so
  // read it first to tell later whether the link worked.
  final launchUri = Uri.base;

  await Supabase.initialize(
    url: "https://alrredmofclplpaezvua.supabase.co",
    publishableKey: "sb_publishable_Q1PN3VBUFt9mp_R1z0WsTA_TeRzSCYf",
  );

  // Pass the key at build/run time, e.g.
  //   flutter run -d chrome --dart-define=STRIPE_PUBLISHABLE_KEY=pk_test_...
  // A publishable key is safe in the client; the secret key is not, and
  // lives only in the create-payment-intent Edge Function.
  final stripeKey = dotenv.get('STRIPE_PUBLISHABLE_KEY');
  assert(stripeKey.isNotEmpty, 'Missing --dart-define=STRIPE_PUBLISHABLE_KEY');
  await StripeService.initialise(stripeKey);

  configureDependencies();
  getIt<AuthManager>().recordLaunchLink(launchUri);

  // Not awaited: the app opens right away. A failure only matters once the
  // user tries to add seats, which re-checks sign-in.
  getIt<AuthManager>().signInInBackground();

  runApp(const MyApp());
}

void configureDependencies() {
  getIt.registerSingleton<GoTrueClient>(Supabase.instance.client.auth);
  getIt.registerSingleton<PostgrestClient>(Supabase.instance.client.rest);
  getIt.registerSingleton<SupabaseStorageClient>(
    Supabase.instance.client.storage,
  );
  getIt.registerSingleton<FunctionsClient>(Supabase.instance.client.functions);
  getIt.registerLazySingleton<StripeService>(() => StripeService());

  getIt.registerLazySingleton<SupabaseApiCalls>(() => SupabaseApiCalls());
  getIt.registerLazySingleton<SupabaseStorageCalls>(
    () => SupabaseStorageCalls(),
  );
  getIt.registerLazySingleton<TurnstileService>(() => TurnstileService());
  getIt.registerLazySingleton<AuthManager>(() => AuthManager());
  getIt.registerLazySingleton<EventRepository>(() => SupabaseEventRepository());
  getIt.registerLazySingleton<CartRepository>(() => SupabaseCartRepository());
  getIt.registerLazySingleton<OrderRepository>(() => SupabaseOrderRepository());
  getIt.registerLazySingleton<CartManager>(
    () => CartManager(),
    dispose: (m) => m.dispose(),
  );
  getIt.registerLazySingleton<EventManager>(
    () => EventManager(),
    dispose: (m) => m.dispose(),
  );
  getIt.registerLazySingleton<MyTicketsManager>(
    () => MyTicketsManager(),
    dispose: (m) => m.dispose(),
  );
  getIt.registerLazySingleton<CheckoutManager>(
    () => CheckoutManager(),
    dispose: (m) => m.dispose(),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Flutter Demo',
      theme: theme,
      debugShowCheckedModeBanner: false,
      routerConfig: appRouter,
    );
  }
}
