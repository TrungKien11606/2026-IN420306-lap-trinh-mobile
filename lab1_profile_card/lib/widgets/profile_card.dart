import 'package:flutter/material.dart';

import '../models/student_profile.dart';

/// Clean minimalist Profile Card matching the reference design, built as a
/// StatelessWidget using Container, BoxDecoration, BorderRadius, BoxShadow,
/// Padding, Image.asset, Text, TextStyle, and SizedBox.
class ProfileCard extends StatelessWidget {
  final StudentProfile profile;

  const ProfileCard({super.key, required this.profile});

  static const double _avatarSize = 132;
  static const double _logoSize = 80;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 340),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF3F51B5).withOpacity(0.08),
              blurRadius: 28,
              spreadRadius: 2,
              offset: const Offset(0, 12),
            ),
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildAvatar(),
              const SizedBox(height: 24),
              Text(
                profile.fullName,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1F2A44),
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                profile.faculty,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF6B7AA1),
                ),
              ),
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                height: 1,
                color: const Color(0xFFDCDFE8),
              ),
              const SizedBox(height: 28),
              _buildSchoolLogo(),
              const SizedBox(height: 18),
              Text(
                profile.school,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF2B2E3A),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                profile.course,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: Color(0xFF8C92A4),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    return Container(
      width: _avatarSize,
      height: _avatarSize,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Color(0xFFECEFF6),
      ),
      child: ClipOval(
        child: Image.asset(
          profile.avatarAsset,
          width: _avatarSize,
          height: _avatarSize,
          fit: BoxFit.cover,
          alignment: const Alignment(0, 0.25),
          errorBuilder: (context, error, stackTrace) {
            return const Icon(
              Icons.person_rounded,
              size: 68,
              color: Color(0xFF6B7AA1),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSchoolLogo() {
    return SizedBox(
      width: _logoSize,
      height: _logoSize,
      child: Image.asset(
        profile.schoolLogoAsset,
        width: _logoSize,
        height: _logoSize,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return const Icon(
            Icons.school_rounded,
            size: 56,
            color: Color(0xFF1565C0),
          );
        },
      ),
    );
  }
}
