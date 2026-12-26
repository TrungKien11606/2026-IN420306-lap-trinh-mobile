import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab1_profile_card/main.dart';
import 'package:lab1_profile_card/models/student_profile.dart';
import 'package:lab1_profile_card/widgets/profile_card.dart';

void main() {
  testWidgets('Profile card displays required minimalist student info',
      (tester) async {
    await tester.pumpWidget(const ProfileCardApp());
    await tester.pump();

    expect(find.text('Hồ sơ cá nhân'), findsOneWidget);
    expect(find.byType(ProfileCard), findsOneWidget);
    expect(find.text(StudentProfile.sample.fullName), findsOneWidget);
    expect(find.text(StudentProfile.sample.faculty), findsOneWidget);
    expect(find.text(StudentProfile.sample.school), findsOneWidget);
    expect(find.text(StudentProfile.sample.course), findsOneWidget);
    expect(find.byType(Image), findsNWidgets(2));
  });
}
