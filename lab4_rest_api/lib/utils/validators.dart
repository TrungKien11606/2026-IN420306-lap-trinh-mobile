/// Shared form validation helpers for Lab 4 auth screens.
String? validateEmail(String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) {
    return 'Vui lòng nhập email';
  }
  final regex = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');
  if (!regex.hasMatch(text)) {
    return 'Email không hợp lệ';
  }
  return null;
}

String? validatePassword(String? value) {
  if (value == null || value.isEmpty) {
    return 'Vui lòng nhập mật khẩu';
  }
  if (value.length < 6) {
    return 'Mật khẩu phải có ít nhất 6 ký tự';
  }
  return null;
}

String? validateName(String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) {
    return 'Vui lòng nhập họ tên';
  }
  if (text.length < 2) {
    return 'Họ tên quá ngắn';
  }
  return null;
}
