import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'exam_screen.dart';

/// Địa chỉ backend. Android Emulator gọi máy chủ trên máy tính qua 10.0.2.2.
const String _apiBaseEnv = String.fromEnvironment('API_BASE');

String get apiBase {
  if (_apiBaseEnv.isNotEmpty) return _apiBaseEnv;
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    return 'http://10.0.2.2:8000/api/v1';
  }
  return 'http://localhost:8000/api/v1';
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
  final r = await http.get(Uri.parse('$apiBase/exams'));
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
  final r = await http.get(Uri.parse('$apiBase/exams/$id'));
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
  final r = await http.post(
    Uri.parse('$apiBase/exams/$examId/submit'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({
      'student_id': studentId,
      'answers': {
        for (final e in answers.entries)
          if (e.value != null) e.key.toString(): e.value,
      },
    }),
  );
  final j = _decode(r) as Map<String, dynamic>;
  return {
    for (final x in j['results'] as List<dynamic>)
      (x as Map<String, dynamic>)['no'] as int:
          QResult(x['correct'] as int, x['hint'] as String?),
  };
}
