import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab4_rest_api/main.dart';
import 'package:lab4_rest_api/models/auth_response.dart';
import 'package:lab4_rest_api/utils/validators.dart';

void main() {
  group('AuthResponse parsing', () {
    test('parses successful login response', () {
      final result = AuthResponse.fromHttpResponse(
        statusCode: 200,
        json: {
          'code': 0,
          'message': 'success',
          'data': {'Name': 'Trung Kiên', 'Token': 'sample-token'},
        },
      );
      expect(result.success, isTrue);
      expect(result.userName, 'Trung Kiên');
      expect(result.token, 'sample-token');
    });

    test('parses failed business response', () {
      final result = AuthResponse.fromHttpResponse(
        statusCode: 200,
        json: {'code': 1, 'message': 'invalid username or password'},
      );
      expect(result.success, isFalse);
      expect(result.message, 'invalid username or password');
    });
  });

  test('validators check email and password properly', () {
    expect(validateEmail(''), isNotNull);
    expect(validateEmail('not-an-email'), isNotNull);
    expect(validateEmail('user@example.com'), isNull);
    expect(validatePassword('123'), isNotNull);
    expect(validatePassword('123456'), isNull);
  });

  testWidgets('LoginScreen shows validation errors when submitting empty form',
      (tester) async {
    await tester.pumpWidget(const RestApiApp());
    await tester.tap(find.widgetWithText(FilledButton, 'Đăng nhập'));
    await tester.pump();

    expect(find.text('Vui lòng nhập email'), findsOneWidget);
    expect(find.text('Vui lòng nhập mật khẩu'), findsOneWidget);
  });
}
