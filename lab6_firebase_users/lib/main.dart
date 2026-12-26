import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'screens/splash_screen.dart';
import 'widgets/app_status_badges.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  String? initError;

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (error) {
    initError = error.toString();
  }

  runApp(FirebaseUsersApp(initError: initError));
}

class FirebaseUsersApp extends StatelessWidget {
  final String? initError;

  const FirebaseUsersApp({super.key, this.initError});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lab 6 - Firebase User Management',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1565C0),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: initError == null
          ? const SplashScreen()
          : StateMessageView(
              title: 'Chưa hoàn tất cấu hình Firebase',
              message: initError!,
              icon: Icons.cloud_off_rounded,
              iconColor: Colors.orange.shade800,
            ),
    );
  }
}
