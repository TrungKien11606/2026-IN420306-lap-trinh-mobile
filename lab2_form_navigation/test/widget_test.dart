import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab2_form_navigation/main.dart';

void main() {
  testWidgets('BottomNavigationBar switches between Home, Search, and Camera',
      (tester) async {
    await tester.pumpWidget(const FormNavigationApp());

    expect(find.text('Đăng ký thông tin du khách'), findsOneWidget);

    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();
    expect(find.text('Ô tô'), findsWidgets);
    expect(find.text('Tàu hỏa'), findsWidgets);
    expect(find.text('Xe đạp'), findsWidgets);

    await tester.tap(find.text('Camera'));
    await tester.pumpAndSettle();
    expect(find.text('Màn hình Camera'), findsOneWidget);
  });

  testWidgets('Form validates fields requiring more than 3 characters',
      (tester) async {
    await tester.pumpWidget(const FormNavigationApp());

    final lastNameField = find.widgetWithText(TextFormField, 'Họ');
    final firstNameField = find.widgetWithText(TextFormField, 'Tên');
    await tester.enterText(lastNameField, 'Ab');
    await tester.enterText(firstNameField, 'Cd');

    final submitButton = find.text('Gửi thông tin');
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pump();

    expect(find.text('Họ phải trên 3 ký tự'), findsOneWidget);
    expect(find.text('Tên phải trên 3 ký tự'), findsOneWidget);
    expect(find.text('Vui lòng chọn ngày sinh'), findsOneWidget);
  });

  testWidgets('Drawer opens and displays required ListTile entries',
      (tester) async {
    await tester.pumpWidget(const FormNavigationApp());
    final scaffoldState = tester.firstState<ScaffoldState>(
      find.byType(Scaffold),
    );
    scaffoldState.openDrawer();
    await tester.pumpAndSettle();

    expect(find.text('Hộp thư'), findsOneWidget);
    expect(find.text('Chính'), findsOneWidget);
    expect(find.text('Mạng xã hội'), findsOneWidget);
    expect(find.text('Khuyến mãi'), findsOneWidget);
  });
}
