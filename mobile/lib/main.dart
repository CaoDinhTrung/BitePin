// import 'package:flutter/material.dart';
// import 'package:flutter_dotenv/flutter_dotenv.dart';
// import 'package:flutter/foundation.dart';
// import 'package:google_sign_in/google_sign_in.dart';
// import 'infrastructure/core/injector.dart';
// import 'presentation/core/bitepin_theme.dart';
// import 'presentation/pages/auth_page.dart';

// Future<void> initGoogleSignIn() async {
//   final webClientId = dotenv.env['GOOGLE_WEB_CLIENT_ID']?.trim();
//   final iosClientId = dotenv.env['GOOGLE_IOS_CLIENT_ID']?.trim();

//   assert(
//     webClientId != null &&
//         webClientId.isNotEmpty &&
//         !webClientId.contains('YOUR_WEB_CLIENT_ID'),
//     'GOOGLE_WEB_CLIENT_ID chưa được cấu hình hợp lệ trong .env',
//   );

//   final normalizedWebClientId = webClientId != null && webClientId.isNotEmpty
//       ? webClientId
//       : null;
//   final normalizedIosClientId = iosClientId != null && iosClientId.isNotEmpty
//       ? iosClientId
//       : null;

//   await GoogleSignIn.instance.initialize(
//     clientId: kIsWeb ? normalizedWebClientId : normalizedIosClientId,
//   );
// }

// Future<void> main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   await dotenv.load(fileName: '.env');
//   await initGoogleSignIn();
//   await configureDependencies();
//   runApp(const BitePinApp());
// }

// class BitePinApp extends StatelessWidget {
//   const BitePinApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'BitePin',
//       debugShowCheckedModeBanner: false,
//       theme: BitePinTheme.light(),
//       darkTheme: BitePinTheme.dark(),
//       themeMode: ThemeMode.system,
//       home: const AuthPage(),
//     );
//   }
// }
