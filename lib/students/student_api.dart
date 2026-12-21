import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'student_model.dart';

/// Service gọi REST API Python để lấy danh sách sinh viên.
class StudentApi {
  StudentApi({
    String? baseUrl,
    http.Client? client,
  })  : baseUrl = baseUrl ?? resolveDefaultBaseUrl(),
        _client = client ?? http.Client();

  final String baseUrl;
  final http.Client _client;

  /// Tự động chọn địa chỉ API phù hợp cho Web (cùng origin khi deploy/tunnel), Windows hoặc Android.
  static String resolveDefaultBaseUrl() {
    const envUrl = String.fromEnvironment('API_BASE_URL');
    if (envUrl.isNotEmpty) return envUrl;

    if (kIsWeb) {
      final base = Uri.base;
      final isLocalDevPort =
          (base.host == 'localhost' || base.host == '127.0.0.1') &&
              base.port != 8000;
      return isLocalDevPort ? 'http://127.0.0.1:8000' : base.origin;
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000';
    }
    return 'http://127.0.0.1:8000';
  }

  /// Lấy danh sách sinh viên từ endpoint GET /api/students.
  Future<List<Student>> fetchStudents({String? query}) async {
    final uri = Uri.parse('$baseUrl/api/students').replace(
      queryParameters: (query != null && query.trim().isNotEmpty)
          ? {'q': query.trim()}
          : null,
    );

    final response = await _client
        .get(uri, headers: {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception(
        'Lỗi server (${response.statusCode}): ${utf8.decode(response.bodyBytes)}',
      );
    }

    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! List) {
      throw const FormatException('Dữ liệu API trả về không phải danh sách.');
    }

    return decoded
        .map((item) => Student.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
