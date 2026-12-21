import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/kiemtra/exam_screen.dart';

void main() {
  testWidgets('Chọn và bỏ chọn đáp án hoạt động đúng', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ExamScreen(
          questions: [
            Question(
              no: 101,
              text: 'Test Q101',
              options: ['alpha', 'beta', 'gamma', 'delta'],
              correct: 1,
            ),
          ],
          duration: Duration(minutes: 20),
        ),
      ),
    );

    // Chưa chọn: tiến độ 0
    expect(find.text('Test Q101'), findsOneWidget);
    final opt = find.text('beta');
    await tester.tap(opt);
    await tester.pump();
    // Bấm lại để bỏ chọn
    await tester.tap(opt);
    await tester.pump();

    // Bấm Nộp bài -> xác nhận phải báo Chưa trả lời: 1 câu
    await tester.tap(find.text('Nộp bài'));
    await tester.pumpAndSettle();
    expect(find.text('Chưa trả lời: 1 câu'), findsOneWidget);
    await tester.tap(find.text('Làm tiếp'));
    await tester.pumpAndSettle();

    // Chọn lại đáp án đúng và nộp
    await tester.tap(opt);
    await tester.pump();
    await tester.tap(find.text('Nộp bài'));
    await tester.pumpAndSettle();
    expect(find.text('Đã trả lời: 1 câu'), findsOneWidget);
    expect(find.text('Chưa trả lời: 0 câu'), findsOneWidget);
    await tester.tap(find.descendant(
      of: find.byType(AlertDialog),
      matching: find.widgetWithText(FilledButton, 'Nộp bài'),
    ));
    await tester.pumpAndSettle();

    expect(find.text('1/1'), findsNWidgets(2));
    expect(find.text('Đúng'), findsOneWidget);
  });

  testWidgets('Hoán vị đáp án (permA) vẫn chấm điểm chính xác', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ExamScreen(
          questions: [
            Question(
              no: 101,
              text: 'Permuted Q101',
              options: ['opt0', 'opt1', 'opt2_correct', 'opt3'],
              correct: 2,
              permA: true,
            ),
          ],
          duration: Duration(minutes: 20),
        ),
      ),
    );

    // Chọn theo nội dung đáp án đúng bất kể vị trí A/B/C/D sau hoán vị
    await tester.tap(find.text('opt2_correct'));
    await tester.pump();
    await tester.tap(find.text('Nộp bài'));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(
      of: find.byType(AlertDialog),
      matching: find.widgetWithText(FilledButton, 'Nộp bài'),
    ));
    await tester.pumpAndSettle();

    expect(find.text('1/1'), findsNWidgets(2));
    expect(find.text('Đạt 100%  ·  Thời gian 00:00'), findsOneWidget);
  });

  testWidgets('Hoán vị câu hỏi (permQ) giữ nguyên nhóm bài đọc', (tester) async {
    final questions = [
      for (var n = 101; n <= 110; n++)
        Question(
          no: n,
          text: 'Part 5 Q$n',
          options: const ['a', 'b', 'c', 'd'],
          correct: 0,
          permQ: true,
        ),
      const Question(
        no: 131,
        text: '',
        options: ['a', 'b', 'c', 'd'],
        correct: 0,
        passage: 'Passage 131-132',
        permQ: false,
      ),
      const Question(
        no: 132,
        text: '',
        options: ['a', 'b', 'c', 'd'],
        correct: 0,
        passage: 'Passage 131-132',
        permQ: false,
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        home: ExamScreen(questions: questions, duration: const Duration(minutes: 20)),
      ),
    );

    // Mở bảng câu hỏi và kiểm tra thứ tự: 101..110 vẫn nằm trước, 131 và 132 giữ nguyên cuối
    await tester.tap(find.byTooltip('Bảng câu hỏi'));
    await tester.pumpAndSettle();
    final texts = tester
        .widgetList<Text>(find.descendant(of: find.byType(Wrap), matching: find.byType(Text)))
        .map((t) => int.tryParse(t.data ?? ''))
        .whereType<int>()
        .toList();
    expect(texts.length, 12);
    expect(texts.sublist(10), [131, 132]);
    expect(texts.sublist(0, 10).toSet(), {for (var n = 101; n <= 110; n++) n});
  });

  testWidgets('Cảnh báo 15 phút, 5 phút và tự động thu bài khi hết giờ', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ExamScreen(
          questions: [
            Question(
              no: 101,
              text: 'Timer Q101',
              options: ['a', 'b', 'c', 'd'],
              correct: 0,
            ),
          ],
          duration: Duration(minutes: 15, seconds: 2),
        ),
      ),
    );

    // Sau 2 giây -> 15:00 -> hiện cảnh báo 15 phút
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Còn 15 phút! Hãy kiểm tra lại bài làm.'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 5));

    // Tiến tới 05:00 -> hiện cảnh báo 5 phút
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(minutes: 1));
    }
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Còn 5 phút! Hãy kiểm tra lại bài làm.'), findsOneWidget);

    // Tiến tới hết giờ -> tự thu bài và sang ResultScreen
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(minutes: 1));
    }
    await tester.pumpAndSettle();
    expect(find.text('Kết quả bài thi'), findsOneWidget);
    expect(find.text('0/1'), findsNWidgets(2));
  });
}
