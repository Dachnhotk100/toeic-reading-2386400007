import 'package:flutter/material.dart';

// Bảng màu theo thiết kế Figma
const Color kNavy = Color(0xFF142D4E);
const Color kBlue = Color(0xFF2563EB);
const Color kBg = Color(0xFFF8FAFC);
const Color kLine = Color(0xFFE2E8F0);
const Color kMute = Color(0xFF475569);
const Color kOk = Color(0xFF047857);
const Color kBad = Color(0xFFB91C1C);
const Color kWarn = Color(0xFFF59E0B);
const Color kBlueSoft = Color(0xFFEFF6FF);
const Color kOkSoft = Color(0xFFECFDF5);
const Color kBadSoft = Color(0xFFFEF2F2);
const Color kWarnSoft = Color(0xFFFEF3C7);

ThemeData buildTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: kBlue).copyWith(
      primary: kBlue,
      surface: Colors.white,
    ),
    scaffoldBackgroundColor: kBg,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: kNavy,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: kNavy,
        fontSize: 18,
        fontWeight: FontWeight.w700,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: Color(0xFFDBEAFE),
    ),
  );
}

/// Thẻ trắng bo góc 16 có bóng nhẹ.
BoxDecoration cardDeco({Color color = Colors.white}) => BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(16),
      boxShadow: const [
        BoxShadow(color: Color(0x120F172A), blurRadius: 10, offset: Offset(0, 2)),
      ],
    );

/// Part của câu hỏi theo số câu (TOEIC Reading: 101-130 / 131-146 / 147-200).
int partOf(int no) => no <= 130 ? 5 : (no <= 146 ? 6 : 7);

class ResultRecord {
  const ResultRecord({
    required this.title,
    required this.correct,
    required this.wrong,
    required this.skipped,
    required this.used,
    required this.at,
  });

  final String title;
  final int correct;
  final int wrong;
  final int skipped;
  final Duration used;
  final DateTime at;

  int get total => correct + wrong + skipped;
  double get percent => total == 0 ? 0 : correct / total * 100;
}

/// Trạng thái dùng chung của app (mã sinh viên, lịch sử bài làm trong phiên).
class AppState {
  static String studentId = '2386400007';
  static const String studentName = 'Phạm Nguyễn Quốc Bình';
  static const String studentClass = '23DKHA1';
  static final ValueNotifier<List<ResultRecord>> history =
      ValueNotifier<List<ResultRecord>>(<ResultRecord>[]);

  static void addResult(ResultRecord r) {
    history.value = [r, ...history.value];
  }
}

String fmtDuration(Duration d) {
  final m = d.inMinutes.toString().padLeft(2, '0');
  final s = (d.inSeconds % 60).toString().padLeft(2, '0');
  return '$m:$s';
}

String fmtDate(DateTime d) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(d.day)}/${two(d.month)}/${d.year} ${two(d.hour)}:${two(d.minute)}';
}
