import 'package:flutter/material.dart';
import 'infrastructure/core/injector.dart';
import 'presentation/core/bitepin_theme.dart';
import 'presentation/pages/auth_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  runApp(const BitePinApp());
}

class BitePinApp extends StatelessWidget {
  const BitePinApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BitePin',
      debugShowCheckedModeBanner: false,
      theme: BitePinTheme.light(),
      darkTheme: BitePinTheme.dark(),
      themeMode: ThemeMode.system,
      home: const AuthPage(),
    );
  }
}
