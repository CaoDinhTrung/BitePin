import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'infrastructure/core/di/injection.dart';
import 'presentation/core/design_system.dart';
import 'presentation/pages/map/discovery_shell.dart';
import 'presentation/pages/auth/login_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  final String supabaseUrl = dotenv.env['SUPABASE_URL']?.trim() ?? '';
  final String supabasePublishableKey =
      dotenv.env['SUPABASE_PUBLISHABLE_KEY']?.trim() ?? '';
  final String authRedirectUrl =
      dotenv.env['SUPABASE_AUTH_REDIRECT_URL']?.trim() ?? '';
  if (supabaseUrl.isEmpty ||
      supabasePublishableKey.isEmpty ||
      (!kIsWeb && authRedirectUrl.isEmpty)) {
    throw StateError(
      'Supabase URL, publishable key, and native auth redirect are required.',
    );
  }
  await Supabase.initialize(
    url: supabaseUrl,
    publishableKey: supabasePublishableKey,
  );
  final mapboxToken = dotenv.maybeGet('MAPBOX_PUBLIC_TOKEN') ?? '';
  if (mapboxToken.startsWith('pk.') &&
      !mapboxToken.contains('example') &&
      (kIsWeb ||
          defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS)) {
    MapboxOptions.setAccessToken(mapboxToken);
  }
  configureDependencies();
  runApp(const BitePinShowcaseApp());
}

class BitePinShowcaseApp extends StatefulWidget {
  const BitePinShowcaseApp({super.key});

  @override
  State<BitePinShowcaseApp> createState() => _BitePinShowcaseAppState();
}

class _BitePinShowcaseAppState extends State<BitePinShowcaseApp> {
  late final ValueNotifier<ThemeMode> _themeModeNotifier;
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    _themeModeNotifier = ValueNotifier<ThemeMode>(ThemeMode.system);
  }

  @override
  void dispose() {
    _themeModeNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: _themeModeNotifier,
      builder: (BuildContext context, ThemeMode themeMode, Widget? child) {
        return MaterialApp(
          navigatorKey: _navigatorKey,
          title: 'BitePin',
          debugShowCheckedModeBanner: false,
          theme: BitePinTheme.light(),
          darkTheme: BitePinTheme.dark(),
          themeMode: themeMode,
          home: LoginPage(onAuthenticated: _openApp),
          routes: <String, WidgetBuilder>{
            '/app': (BuildContext context) =>
                DiscoveryShell(themeModeNotifier: _themeModeNotifier),
          },
        );
      },
    );
  }

  void _openApp() {
    final NavigatorState? navigator = _navigatorKey.currentState;
    if (navigator == null) {
      throw StateError('The app navigator is not ready.');
    }
    navigator.pushNamedAndRemoveUntil<void>(
      '/app',
      (Route<dynamic> route) => false,
    );
  }
}
