import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';

import 'domain/abs_repositories/i_auth_repository.dart';
import 'domain/core/either.dart';
import 'domain/entities/user_entity.dart';
import 'infrastructure/core/di/injection.dart';
import 'presentation/core/design_system.dart';
import 'presentation/pages/auth/login_page.dart';
import 'presentation/pages/auth/verify_email_page.dart';
import 'presentation/pages/map/discovery_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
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
            '/app': (BuildContext context) => _AuthenticatedAppGate(
              themeModeNotifier: _themeModeNotifier,
              onLogin: _openApp,
              onLogout: _openLogin,
            ),
          },
          onGenerateRoute: _routeForIncomingLink,
        );
      },
    );
  }

  Route<dynamic>? _routeForIncomingLink(RouteSettings settings) {
    final Uri? uri = Uri.tryParse(settings.name ?? '');
    if (uri == null ||
        (uri.host != 'auth-callback' && uri.path != '/auth-callback')) {
      return null;
    }
    if (uri.queryParameters['type'] != 'signup') {
      return MaterialPageRoute<void>(builder: (_) => const LoginPage());
    }
    return MaterialPageRoute<void>(
      builder: (_) => VerifyEmailPage(
        tokenHash: uri.queryParameters['token_hash'],
        email: uri.queryParameters['email'],
      ),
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

  void _openLogin() {
    final NavigatorState? navigator = _navigatorKey.currentState;
    if (navigator == null) return;
    navigator.pushAndRemoveUntil<void>(
      MaterialPageRoute<void>(builder: (_) => const LoginPage()),
      (Route<dynamic> route) => false,
    );
  }
}

class _AuthenticatedAppGate extends StatefulWidget {
  const _AuthenticatedAppGate({
    required this.themeModeNotifier,
    required this.onLogin,
    required this.onLogout,
  });

  final ValueNotifier<ThemeMode> themeModeNotifier;
  final VoidCallback onLogin;
  final VoidCallback onLogout;

  @override
  State<_AuthenticatedAppGate> createState() => _AuthenticatedAppGateState();
}

class _AuthenticatedAppGateState extends State<_AuthenticatedAppGate> {
  late final Future<User?> _userFuture = _restoreUser();

  Future<User?> _restoreUser() async {
    final Either<Failure, User?> result = await getIt<IAuthRepository>()
        .restoreSession();
    return result.fold((Failure _) => null, (User? user) => user);
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<User?>(
    future: _userFuture,
    builder: (BuildContext context, AsyncSnapshot<User?> snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      final User? user = snapshot.data;
      if (user == null) {
        return LoginPage(onAuthenticated: widget.onLogin);
      }
      return DiscoveryShell(
        user: user,
        themeModeNotifier: widget.themeModeNotifier,
        onLogout: widget.onLogout,
      );
    },
  );
}
