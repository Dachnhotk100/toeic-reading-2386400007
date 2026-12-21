import 'package:flutter/material.dart';

import 'common.dart';
import 'exam_list_screen.dart';

// ============================================================================
// ĐĂNG NHẬP
// ============================================================================
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _id = TextEditingController(text: AppState.studentId);

  @override
  void dispose() {
    _id.dispose();
    super.dispose();
  }

  void _login() {
    final v = _id.text.trim();
    if (v.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('Vui lòng nhập mã sinh viên.'),
        ),
      );
      return;
    }
    AppState.studentId = v;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const HomeShell()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kNavy,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: kBlue,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Icon(Icons.school_rounded, color: Colors.white, size: 34),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'TOEIC Reading',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Đăng nhập bằng mã sinh viên để làm bài thi.',
                    style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 15),
                  ),
                  const SizedBox(height: 28),
                  TextField(
                    controller: _id,
                    keyboardType: TextInputType.number,
                    onSubmitted: (_) => _login(),
                    style: const TextStyle(fontSize: 16),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      hintText: 'Mã sinh viên',
                      prefixIcon: const Icon(Icons.badge_outlined),
                      contentPadding: const EdgeInsets.symmetric(vertical: 18),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(onPressed: _login, child: const Text('Đăng nhập')),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// KHUNG CHÍNH + THANH ĐIỀU HƯỚNG 5 MỤC
// ============================================================================
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  static const _titles = ['Trang chủ', 'Đề thi', 'Lịch sử', 'Kết quả', 'Cá nhân'];

  @override
  Widget build(BuildContext context) {
    final Widget body;
    switch (_tab) {
      case 0:
        body = ExamListView(
          key: const ValueKey('home'),
          header: Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Xin chào, ${AppState.studentName}',
                    style: const TextStyle(color: kMute)),
                const SizedBox(height: 4),
                const Text('Đề thi dành cho bạn',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
              ],
            ),
          ),
        );
        break;
      case 1:
        body = const ExamListView(key: ValueKey('exams'));
        break;
      case 2:
        body = const _HistoryTab();
        break;
      case 3:
        body = const _LatestResultTab();
        break;
      default:
        body = const _ProfileTab();
    }
    return Scaffold(
      appBar: AppBar(title: Text(_titles[_tab])),
      body: body,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Trang chủ'),
          NavigationDestination(icon: Icon(Icons.menu_book_outlined), label: 'Đề thi'),
          NavigationDestination(icon: Icon(Icons.history), label: 'Lịch sử'),
          NavigationDestination(icon: Icon(Icons.emoji_events_outlined), label: 'Kết quả'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Cá nhân'),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.inbox_outlined, size: 56, color: kLine),
            const SizedBox(height: 10),
            Text(text, textAlign: TextAlign.center, style: const TextStyle(color: kMute)),
          ],
        ),
      ),
    );
  }
}

class _HistoryTab extends StatelessWidget {
  const _HistoryTab();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<ResultRecord>>(
      valueListenable: AppState.history,
      builder: (context, list, _) {
        if (list.isEmpty) return const _EmptyState('Bạn chưa làm bài thi nào.');
        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: list.length,
          itemBuilder: (context, i) {
            final r = list[i];
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: cardDeco(),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(r.title,
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                        const SizedBox(height: 4),
                        Text('${fmtDate(r.at)}  ·  ${fmtDuration(r.used)}',
                            style: const TextStyle(color: kMute, fontSize: 12)),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('${r.correct}/${r.total}',
                          style: const TextStyle(
                              fontSize: 20, fontWeight: FontWeight.w800, color: kBlue)),
                      Text('${r.percent.toStringAsFixed(0)}% đúng',
                          style: const TextStyle(color: kMute, fontSize: 12)),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _LatestResultTab extends StatelessWidget {
  const _LatestResultTab();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<ResultRecord>>(
      valueListenable: AppState.history,
      builder: (context, list, _) {
        if (list.isEmpty) return const _EmptyState('Chưa có kết quả. Hãy làm một bài thi.');
        final r = list.first;
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(r.title, textAlign: TextAlign.center, style: const TextStyle(color: kMute)),
            const SizedBox(height: 14),
            Center(
              child: Container(
                width: 160,
                height: 160,
                decoration: const BoxDecoration(shape: BoxShape.circle, color: kBlue),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('${r.correct}/${r.total}',
                        style: const TextStyle(
                            color: Colors.white, fontSize: 40, fontWeight: FontWeight.w800)),
                    const Text('câu đúng',
                        style: TextStyle(color: Colors.white, fontSize: 13)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: Text(
                'Đạt ${r.percent.toStringAsFixed(0)}%  ·  Sai ${r.wrong}  ·  Bỏ qua ${r.skipped}',
                style: const TextStyle(color: kMute, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ProfileTab extends StatelessWidget {
  const _ProfileTab();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: cardDeco(),
          child: Row(
            children: [
              const CircleAvatar(
                radius: 32,
                backgroundColor: kBlue,
                child: Text('BN',
                    style: TextStyle(
                        color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(AppState.studentName,
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text('MSSV: ${AppState.studentId}',
                        style: const TextStyle(color: kMute)),
                    const Text('Lớp: ${AppState.studentClass}',
                        style: TextStyle(color: kMute)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        OutlinedButton(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
            foregroundColor: kBad,
            side: const BorderSide(color: kBad),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          onPressed: () => Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const LoginScreen()),
            (r) => false,
          ),
          child: const Text('Đăng xuất'),
        ),
      ],
    );
  }
}
