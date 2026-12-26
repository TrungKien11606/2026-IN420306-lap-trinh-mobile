import 'package:flutter/foundation.dart';

/// Manages the shared circular container radius across pages using ChangeNotifier.
class ContainerDimensionController extends ChangeNotifier {
  static const int minRadius = 10;
  static const int maxRadius = 200;

  double _radius = 50.0;
  String? _errorMessage;

  double get radius => _radius;
  String? get errorMessage => _errorMessage;

  /// Updates the radius directly when the value is inside [minRadius, maxRadius].
  void updateRadius(double newRadius) {
    if (newRadius < minRadius || newRadius > maxRadius) {
      _errorMessage =
          'Bán kính phải là số nguyên từ $minRadius đến $maxRadius px.';
      notifyListeners();
      return;
    }
    _radius = newRadius;
    _errorMessage = null;
    notifyListeners();
  }

  /// Validates raw text input (digits 0-9 only, integer between 10 and 200).
  /// Returns true when valid and state was updated.
  bool validateAndUpdate(String rawInput) {
    final trimmed = rawInput.trim();
    if (trimmed.isEmpty) {
      _errorMessage = 'Vui lòng nhập giá trị bán kính.';
      notifyListeners();
      return false;
    }

    if (!RegExp(r'^[0-9]+$').hasMatch(trimmed)) {
      _errorMessage = 'Chỉ được nhập các chữ số từ 0 đến 9.';
      notifyListeners();
      return false;
    }

    final parsed = int.tryParse(trimmed);
    if (parsed == null || parsed < minRadius || parsed > maxRadius) {
      _errorMessage =
          'Bán kính phải nằm trong khoảng từ $minRadius đến $maxRadius.';
      notifyListeners();
      return false;
    }

    updateRadius(parsed.toDouble());
    return true;
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }
}
