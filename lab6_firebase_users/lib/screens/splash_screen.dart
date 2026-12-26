import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../widgets/app_status_badges.dart';
import 'home_screen.dart';
import 'login_screen.dart';

/// Entry gate listening to Firebase `authStateChanges()` to keep the user
/// signed in across app restarts and route to LoginScreen or HomeScreen.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: AuthService.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const StateMessageView(
            title: 'Lab 6 • Firebase Users',
            message: 'Đang kiểm tra phiên đăng nhập...',
            loading: true,
          );
        }

        final user = snapshot.data;
        if (user == null) {
          return const LoginScreen();
        }
        return HomeScreen(key: ValueKey(user.uid), uid: user.uid);
      },
    );
  }
}
