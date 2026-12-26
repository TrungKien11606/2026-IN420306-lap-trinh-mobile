/// Represents the parsed result from the auth REST API (register / login).
class AuthResponse {
  final bool success;
  final String message;
  final Map<String, dynamic>? data;
  final int? statusCode;

  const AuthResponse({
    required this.success,
    required this.message,
    this.data,
    this.statusCode,
  });

  String? get userName => (data?['Name'] ?? data?['name']) as String?;

  String? get email => (data?['Email'] ?? data?['email']) as String?;

  String? get token => (data?['Token'] ?? data?['token']) as String?;

  factory AuthResponse.fromHttpResponse({
    required int statusCode,
    required Map<String, dynamic>? json,
  }) {
    final isHttpOk = statusCode >= 200 && statusCode < 300;
    final code = json?['code'];
    final isBusinessOk = code == null || code == 0;
    final success = isHttpOk && isBusinessOk;

    final rawMessage = json?['message']?.toString().trim();
    final message = (rawMessage != null && rawMessage.isNotEmpty)
        ? rawMessage
        : (success
            ? 'Thao tác thành công.'
            : 'Yêu cầu thất bại (HTTP $statusCode).');

    final rawData = json?['data'];
    final data = rawData is Map<String, dynamic> ? rawData : null;

    return AuthResponse(
      success: success,
      message: message,
      data: data,
      statusCode: statusCode,
    );
  }
}
