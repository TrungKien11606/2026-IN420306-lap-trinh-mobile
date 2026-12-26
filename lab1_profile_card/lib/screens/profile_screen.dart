import 'package:flutter/material.dart';

import '../models/student_profile.dart';
import '../widgets/profile_card.dart';

/// Screen displaying the minimalist student ProfileCard matching the reference.
class ProfileScreen extends StatelessWidget {
  final StudentProfile profile;

  const ProfileScreen({
    super.key,
    this.profile = StudentProfile.sample,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4FC),
      appBar: AppBar(
        title: const Text(
          'Hồ sơ cá nhân',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w500,
            color: Color(0xFF242938),
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: const Color(0xFFEBEDF5),
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: ProfileCard(profile: profile),
          ),
        ),
      ),
    );
  }
}
