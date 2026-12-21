import 'package:flutter/material.dart';

// Bảng màu Tím (Violet) + bo góc lớn (×1.3) theo gói thiết kế Phạm Nguyễn Quốc Bình
const Color kInk = Color(0xFF0F172A);
const Color kNavy = Color(0xFF4C1D95);
const Color kBlue = Color(0xFF7C3AED);
const Color kBg = Color(0xFFF7F5FF);
const Color kMutedBg = Color(0xFFF0ECFB);
const Color kLine = Color(0xFFE2E8F0);
const Color kMute = Color(0xFF64748B);
const Color kOk = Color(0xFF15803D);
const Color kBad = Color(0xFFB91C1C);
const Color kWarn = Color(0xFFD97706);
const Color kBlueSoft = Color(0xFFF5F3FF);
const Color kNavIndicator = Color(0xFFEDE9FE);
const Color kOkSoft = Color(0xFFDCFCE7);
const Color kBadSoft = Color(0xFFFEE2E2);
const Color kWarnSoft = Color(0xFFFEF3C7);

// Hệ số bo góc ×1.3 so với bản cơ bản (16 -> 21, 10 -> 13, 24 -> 31)
const double kRadius = 21;
const double kRadiusSm = 13;
const double kRadiusLg = 28;

ThemeData buildTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: kBlue).copyWith(
      primary: kBlue,
      secondary: kNavy,
      surface: Colors.white,
    ),
    scaffoldBackgroundColor: kBg,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: kInk,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      surfaceTintColor: Colors.transparent,
      shape: Border(bottom: BorderSide(color: kLine)),
      titleTextStyle: TextStyle(
        color: kInk,
        fontSize: 18,
        fontWeight: FontWeight.w800,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: kBlue,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadius)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadius)),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: kNavIndicator,
      iconTheme: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const IconThemeData(color: kBlue);
        }
        return const IconThemeData(color: kMute);
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: kBlue,
          );
        }
        return const TextStyle(fontSize: 12, color: kMute);
      }),
    ),
  );
}

/// Thẻ trắng bo góc lớn (×1.3 = 21) có viền mảnh và bóng nhẹ.
BoxDecoration cardDeco({Color color = Colors.white, Color? borderColor}) =>
    BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(kRadius),
      border: Border.all(color: borderColor ?? kLine),
      boxShadow: const [
        BoxShadow(color: Color(0x0D4C1D95), blurRadius: 12, offset: Offset(0, 3)),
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
