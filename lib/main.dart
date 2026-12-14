// import 'package:flutter/material.dart';
// import 'auth_and_archive/login_screen.dart';
// import 'theme/app_theme.dart';
//
// void main() {
//   WidgetsFlutterBinding.ensureInitialized();
//   runApp(const TravelBuddieApp());
// }
//
// class TravelBuddieApp extends StatelessWidget {
//   const TravelBuddieApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'TravelBuddie',
//       debugShowCheckedModeBanner: false,
//       theme: AppTheme.lightTheme,
//       home: const LoginScreen(),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth_and_archive/login_screen.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://idbqptestfbdoicmjelt.supabase.co',
    anonKey: 'sb_publishable__i0-nsrmze33f3UfSY04fw_NB2ZdLBz',
  );

  runApp(const TravelBuddieApp());
}

class TravelBuddieApp extends StatelessWidget {
  const TravelBuddieApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TravelBuddie',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const LoginScreen(),
    );
  }
}