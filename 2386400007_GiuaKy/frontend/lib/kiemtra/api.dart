import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'exam_screen.dart';

/// Địa chỉ backend. Genymotion dùng 10.0.3.2; Android Studio AVD dùng 10.0.2.2.
const String _apiBaseEnv = String.fromEnvironment('API_BASE');
String? _customApiBase;
String? _autoResolvedBase;

bool get _isAndroidNative =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

String get defaultApiBase {
  if (_apiBaseEnv.isNotEmpty) return _apiBaseEnv;
  if (_isAndroidNative) {
    return _autoResolvedBase ?? 'http://10.0.3.2:8000/api/v1';
  }
  return 'http://localhost:8000/api/v1';
}

String get apiBase => _customApiBase ?? defaultApiBase;

void setCustomApiBase(String? url) {
  final cleaned = url?.trim();
  _autoResolvedBase = null;
  _customApiBase = (cleaned == null || cleaned.isEmpty)
      ? null
      : cleaned.replaceAll(RegExp(r'/+$'), '');
}

Future<http.Response> _sendWithFallback(
  Future<http.Response> Function(String base) send,
) async {
  final primary = apiBase;
  try {
    return await send(primary);
  } catch (_) {
    if (_customApiBase != null || _apiBaseEnv.isNotEmpty || !_isAndroidNative) {
      rethrow;
    }
    const candidates = [
      'http://10.0.3.2:8000/api/v1',
      'http://10.0.2.2:8000/api/v1',
      'http://127.0.0.1:8000/api/v1',
    ];
    for (final base in candidates) {
      if (base == primary) continue;
      try {
        final r = await send(base);
        _autoResolvedBase = base;
        return r;
      } catch (_) {}
    }
    rethrow;
  }
}

class ExamInfo {
  const ExamInfo({
    required this.id,
    required this.title,
    required this.minutes,
    required this.questionCount,
  });

  final int id;
  final String title;
  final int minutes;
  final int questionCount;
}

class LoadedExam {
  const LoadedExam({
    required this.id,
    required this.title,
    required this.minutes,
    required this.questions,
  });

  final int id;
  final String title;
  final int minutes;
  final List<Question> questions;
}

class QResult {
  const QResult(this.correct, this.hint);

  final int correct;
  final String? hint;
}

dynamic _decode(http.Response r) {
  // FastAPI trả JSON UTF-8; decode bằng bytes để không mất dấu tiếng Việt.
  final body = utf8.decode(r.bodyBytes);
  if (r.statusCode != 200) {
    throw Exception('Lỗi máy chủ (${r.statusCode})');
  }
  return jsonDecode(body);
}

Future<List<ExamInfo>> fetchExams() async {
  final r = await _sendWithFallback(
    (base) => http
        .get(Uri.parse('$base/exams'))
        .timeout(const Duration(seconds: 6)),
  );
  final list = _decode(r) as List<dynamic>;
  return [
    for (final item in list)
      ExamInfo(
        id: (item as Map<String, dynamic>)['exam_id'] as int,
        title: item['title'] as String,
        minutes: item['duration_minutes'] as int,
        questionCount: (item['question_count'] ?? 0) as int,
      ),
  ];
}

Future<LoadedExam> fetchExam(int id) async {
  final r = await _sendWithFallback(
    (base) => http
        .get(Uri.parse('$base/exams/$id'))
        .timeout(const Duration(seconds: 8)),
  );
  final j = _decode(r) as Map<String, dynamic>;
  final passages = <int, String>{
    for (final p in j['passages'] as List<dynamic>)
      (p as Map<String, dynamic>)['passage_id'] as int: p['body'] as String,
  };
  final questions = <Question>[
    for (final q in j['questions'] as List<dynamic>)
      Question(
        no: (q as Map<String, dynamic>)['no'] as int,
        text: (q['text'] ?? '') as String,
        options: [for (final o in q['options'] as List<dynamic>) o as String],
        correct: -1, // đáp án đúng chỉ có sau khi nộp bài
        passage: q['passage_id'] == null ? null : passages[q['passage_id'] as int],
        permQ: q['perm_q'] == true,
        permA: q['perm_a'] == true,
      ),
  ];
  return LoadedExam(
    id: j['exam_id'] as int,
    title: j['title'] as String,
    minutes: j['duration_minutes'] as int,
    questions: questions,
  );
}

/// Nộp bài, trả về đáp án đúng và gợi ý của từng câu (theo số câu).
Future<Map<int, QResult>> submitExam(
  int examId,
  String studentId,
  Map<int, int?> answers,
) async {
  final r = await _sendWithFallback(
    (base) => http
        .post(
          Uri.parse('$base/exams/$examId/submit'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'student_id': studentId,
            'answers': {
              for (final e in answers.entries)
                if (e.value != null) e.key.toString(): e.value,
            },
          }),
        )
        .timeout(const Duration(seconds: 8)),
  );
  final j = _decode(r) as Map<String, dynamic>;
  return {
    for (final x in j['results'] as List<dynamic>)
      (x as Map<String, dynamic>)['no'] as int:
          QResult(x['correct'] as int, x['hint'] as String?),
  };
}

/// Lấy bản nháp đã lưu tạm trên server (nếu có).
Future<Map<int, int?>> fetchExamDraft(int examId, String studentId) async {
  if (studentId.trim().isEmpty) return {};
  final r = await _sendWithFallback(
    (base) => http
        .get(
          Uri.parse('$base/exams/$examId/draft').replace(
            queryParameters: {'student_id': studentId},
          ),
        )
        .timeout(const Duration(seconds: 5)),
  );
  final j = _decode(r) as Map<String, dynamic>;
  final raw = j['answers'];
  if (raw is! Map) return {};
  final out = <int, int?>{};
  for (final e in raw.entries) {
    final qNo = int.tryParse(e.key.toString());
    if (qNo != null && e.value is int) {
      out[qNo] = e.value as int;
    }
  }
  return out;
}

/// Lưu nháp đáp án đang chọn lên server để phòng mất kết nối.
Future<void> saveExamDraft(
  int examId,
  String studentId,
  Map<int, int?> answers,
) async {
  if (studentId.trim().isEmpty) return;
  await _sendWithFallback(
    (base) => http
        .put(
          Uri.parse('$base/exams/$examId/draft'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'student_id': studentId,
            'answers': {
              for (final e in answers.entries)
                if (e.value != null) e.key.toString(): e.value,
            },
          }),
        )
        .timeout(const Duration(seconds: 5)),
  );
}
