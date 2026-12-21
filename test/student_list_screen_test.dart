import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:flutter_application_1/students/student_api.dart';
import 'package:flutter_application_1/students/student_list_screen.dart';

void main() {
  testWidgets('StudentListScreen renders student data from API', (
    WidgetTester tester,
  ) async {
    final mockClient = MockClient((request) async {
      expect(request.url.path, '/api/students');
      final payload = [
        {
          'ma_sv': '2386400007',
          'ho_ten': 'Phạm Nguyễn Quốc Bình',
          'ngay_sinh': '2005-03-15',
          'gioi_tinh': 'Nam',
          'lop': '23DTH1A',
          'nganh': 'Công nghệ thông tin',
          'email': 'binh.pnq@sv.edu.vn',
          'so_dien_thoai': '0901234567',
          'gpa': 3.65,
        },
      ];
      return http.Response.bytes(
        utf8.encode(jsonEncode(payload)),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });

    final api = StudentApi(baseUrl: 'http://127.0.0.1:8000', client: mockClient);

    await tester.pumpWidget(
      MaterialApp(home: StudentListScreen(api: api)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Phạm Nguyễn Quốc Bình'), findsOneWidget);
    expect(find.text('MSSV: 2386400007 • Lớp: 23DTH1A'), findsOneWidget);
    expect(find.text('3.65'), findsOneWidget);
    expect(find.text('1 SV'), findsOneWidget);

    // Tap student card to open detail sheet
    await tester.tap(find.text('Phạm Nguyễn Quốc Bình'));
    await tester.pumpAndSettle();

    expect(find.text('Công nghệ thông tin'), findsOneWidget);
    expect(find.text('0901234567'), findsOneWidget);
  });

  testWidgets('StudentListScreen shows error UI when API fails', (
    WidgetTester tester,
  ) async {
    final mockClient = MockClient((_) async {
      return http.Response('Internal Error', 500);
    });

    final api = StudentApi(baseUrl: 'http://127.0.0.1:8000', client: mockClient);

    await tester.pumpWidget(
      MaterialApp(home: StudentListScreen(api: api)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Không thể kết nối tới Backend API'), findsOneWidget);
    expect(find.text('Thử lại'), findsOneWidget);
  });
}
