import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/auth_response.dart';

/// Exception thrown by [ApiService] with a user-readable Vietnamese message.
class ApiException implements Exception {
  final String message;

  const ApiException(this.message);

  @override
  String toString() => message;
}

/// Handles REST API GET and POST calls for Lab 4.
/// Never fakes success responses if external third-party APIs fail.
class ApiService {
  ApiService._();

  static const String catFactUrl = 'https://catfact.ninja/fact';
  static const String authBaseUrl =
      'http://restapi.adequateshop.com/api/authaccount';

  static const Duration _timeout = Duration(seconds: 15);
  static const Map<String, String> _jsonHeaders = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  /// Sends a GET request to https://catfact.ninja/fact and extracts `fact`.
  static Future<String?> getRandomFact() async {
    try {
      final response = await http.get(Uri.parse(catFactUrl)).timeout(_timeout);

      if (response.statusCode != 200) {
        throw ApiException(
          'Không thể tải dữ liệu từ máy chủ (HTTP ${response.statusCode}).',
        );
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const ApiException('Phản hồi JSON không đúng định dạng.');
      }

      final fact = decoded['fact'] as String?;
      if (fact == null || fact.trim().isEmpty) {
        throw const ApiException('Máy chủ không trả về trường dữ liệu "fact".');
      }

      return fact;
    } on SocketException {
      throw const ApiException(
        'Không thể kết nối mạng. Vui lòng kiểm tra kết nối Internet.',
      );
    } on TimeoutException {
      throw const ApiException(
        'Quá thời gian chờ phản hồi từ máy chủ (timeout).',
      );
    } on FormatException {
      throw const ApiException('Không thể giải mã dữ liệu JSON từ máy chủ.');
    } on http.ClientException catch (error) {
      throw ApiException('Lỗi HTTP client: ${error.message}');
    }
  }

  /// Sends a POST request to register a new user account.
  static Future<AuthResponse> registerUser({
    required String name,
    required String email,
    required String password,
  }) {
    return _postAuth('$authBaseUrl/registration', {
      'name': name,
      'email': email,
      'password': password,
    });
  }

  /// Sends a POST request to authenticate an existing user account.
  static Future<AuthResponse> loginUser({
    required String email,
    required String password,
  }) {
    return _postAuth('$authBaseUrl/login', {
      'email': email,
      'password': password,
    });
  }

  static Future<AuthResponse> _postAuth(
    String url,
    Map<String, dynamic> payload,
  ) async {
    try {
      final response = await http
          .post(
            Uri.parse(url),
            headers: _jsonHeaders,
            body: jsonEncode(payload),
          )
          .timeout(_timeout);

      Map<String, dynamic>? jsonBody;
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          jsonBody = decoded;
        }
      } on FormatException {
        jsonBody = null;
      }

      return AuthResponse.fromHttpResponse(
        statusCode: response.statusCode,
        json: jsonBody,
      );
    } on SocketException {
      return const AuthResponse(
        success: false,
        message: 'Không có kết nối mạng hoặc không truy cập được máy chủ API.',
      );
    } on TimeoutException {
      return const AuthResponse(
        success: false,
        message: 'Hết thời gian chờ phản hồi từ máy chủ (timeout).',
      );
    } on http.ClientException catch (error) {
      return AuthResponse(
        success: false,
        message: 'Lỗi kết nối đến dịch vụ API: ${error.message}',
      );
    }
  }
}
