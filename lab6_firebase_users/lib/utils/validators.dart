/// Form validators shared across Lab 6 authentication and management screens.
String? validateRequired(String? value, String label) {
  if (value == null || value.trim().isEmpty) {
    return 'Vui lòng nhập $label';
  }
  return null;
}

String? validateEmail(String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return 'Vui lòng nhập email';
  if (!RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$').hasMatch(text)) {
    return 'Email không hợp lệ';
  }
  return null;
}

String? validatePhone(String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return 'Vui lòng nhập số điện thoại';
  if (!RegExp(r'^0\d{9,10}$').hasMatch(text)) {
    return 'Số điện thoại phải bắt đầu bằng 0 và gồm 10-11 chữ số';
  }
  return null;
}

String? validatePassword(String? value) {
  if (value == null || value.isEmpty) return 'Vui lòng nhập mật khẩu';
  if (value.length < 6) return 'Mật khẩu phải có ít nhất 6 ký tự';
  return null;
}
