import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:flutter_application_1/main.dart';
import 'package:flutter_application_1/students/student_api.dart';

void main() {
  testWidgets('MyApp displays StudentListScreen smoke test', (
    WidgetTester tester,
  ) async {
    final mockClient = MockClient((_) async {
      return http.Response.bytes(
        utf8.encode(jsonEncode(const [])),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });

    final api = StudentApi(baseUrl: 'http://127.0.0.1:8000', client: mockClient);

    await tester.pumpWidget(MyApp(api: api));
    await tester.pumpAndSettle();

    expect(find.text('Danh sách sinh viên'), findsOneWidget);
    expect(find.text('Không tìm thấy sinh viên nào'), findsOneWidget);
  });
}
