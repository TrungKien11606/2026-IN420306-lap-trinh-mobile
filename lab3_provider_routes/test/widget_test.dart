import 'package:flutter_test/flutter_test.dart';
import 'package:lab3_provider_routes/controllers/container_dimension_controller.dart';
import 'package:lab3_provider_routes/main.dart';
import 'package:provider/provider.dart';

void main() {
  group('ContainerDimensionController', () {
    test('default radius is 50.0', () {
      final controller = ContainerDimensionController();
      expect(controller.radius, 50.0);
      expect(controller.errorMessage, isNull);
    });

    test('accepts integer values between 10 and 200', () {
      final controller = ContainerDimensionController();
      expect(controller.validateAndUpdate('10'), isTrue);
      expect(controller.radius, 10.0);
      expect(controller.validateAndUpdate('150'), isTrue);
      expect(controller.radius, 150.0);
      expect(controller.validateAndUpdate('200'), isTrue);
      expect(controller.radius, 200.0);
      expect(controller.errorMessage, isNull);
    });

    test('rejects empty, non-integer, and out-of-range inputs', () {
      final controller = ContainerDimensionController();
      expect(controller.validateAndUpdate(''), isFalse);
      expect(controller.errorMessage, isNotNull);
      expect(controller.validateAndUpdate('abc'), isFalse);
      expect(controller.validateAndUpdate('12.5'), isFalse);
      expect(controller.validateAndUpdate('9'), isFalse);
      expect(controller.validateAndUpdate('201'), isFalse);
      expect(controller.radius, 50.0);
    });
  });

  testWidgets('Navigates from Page 1 -> Page 2 -> Page 3 and pops back',
      (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ContainerDimensionController(),
        child: const ProviderRoutesApp(),
      ),
    );

    expect(find.text('Page 1 • Provider Studio'), findsOneWidget);

    await tester.ensureVisible(find.text('Đi tới Page 2 (pushNamed)'));
    await tester.tap(find.text('Đi tới Page 2 (pushNamed)'));
    await tester.pumpAndSettle();
    expect(find.text('Page 2 • Trung gian'), findsOneWidget);

    await tester.tap(find.text('Đi tới Page 3 (MaterialPageRoute)'));
    await tester.pumpAndSettle();
    expect(find.text('Page 3 • Đích đến'), findsOneWidget);

    await tester.tap(find.text('Quay lại Page 2 (Navigator.pop)'));
    await tester.pumpAndSettle();
    expect(find.text('Page 2 • Trung gian'), findsOneWidget);
  });
}
