import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'infrastructure/core/di/injection.dart';
import 'presentation/core/design_system.dart';
import 'presentation/pages/design_system_showcase_page.dart';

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

  @override
  void initState() {
    super.initState();
    _themeModeNotifier = ValueNotifier<ThemeMode>(ThemeMode.light);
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
          title: 'BitePin Design System',
          debugShowCheckedModeBanner: false,
          theme: BitePinTheme.light(),
          darkTheme: BitePinTheme.dark(),
          themeMode: themeMode,
          home: DesignSystemShowcasePage(themeModeNotifier: _themeModeNotifier),
        );
      },
    );
  }
}
