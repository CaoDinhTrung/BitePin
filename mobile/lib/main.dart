import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'infrastructure/core/di/injection.dart';
import 'presentation/core/design_system.dart';
import 'presentation/pages/design_system_showcase_page.dart';
import 'presentation/pages/auth/login_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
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
            '/app': (BuildContext context) => DesignSystemShowcasePage(
              themeModeNotifier: _themeModeNotifier,
            ),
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
