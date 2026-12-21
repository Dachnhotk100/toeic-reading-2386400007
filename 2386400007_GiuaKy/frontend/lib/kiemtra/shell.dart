import 'package:flutter/material.dart';

import 'api.dart';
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
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [kNavy, Color(0xFF5B21B6), Color(0xFF6D28D9)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(kRadius),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.28),
                        ),
                      ),
                      child: const Icon(
                        Icons.school_rounded,
                        color: Colors.white,
                        size: 36,
                      ),
                    ),
                    const SizedBox(height: 22),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Lớp 23DKHA1  ·  TOEIC Reading',
                        style: TextStyle(
                          color: Color(0xFFEDE9FE),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'TOEIC Reading',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Đăng nhập bằng mã sinh viên để xem đề thi và làm bài 100 câu / 75 phút.',
                      style: TextStyle(color: Color(0xFFDDD6FE), fontSize: 15, height: 1.45),
                    ),
                    const SizedBox(height: 28),
                    TextField(
                      controller: _id,
                      keyboardType: TextInputType.number,
                      onSubmitted: (_) => _login(),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        hintText: 'Mã sinh viên',
                        prefixIcon: const Icon(Icons.badge_outlined, color: kBlue),
                        contentPadding: const EdgeInsets.symmetric(vertical: 18),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(kRadius),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: kNavy,
                        minimumSize: const Size.fromHeight(54),
                      ),
                      onPressed: _login,
                      child: const Text('Đăng nhập'),
                    ),
                  ],
                ),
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
  int _reloadTick = 0;

  static const _titles = ['Trang chủ', 'Đề thi', 'Lịch sử', 'Kết quả', 'Cá nhân'];

  void _openServerConfig() {
    final ctrl = TextEditingController(text: apiBase);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadiusLg)),
        title: const Row(
          children: [
            Icon(Icons.dns_rounded, color: kBlue),
            SizedBox(width: 10),
            Text('Cấu hình máy chủ', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '• Genymotion (mặc định): 10.0.3.2:8000\n'
              '• Android Studio AVD: 10.0.2.2:8000\n'
              '• Điện thoại thật: IP LAN của máy tính',
              style: TextStyle(fontSize: 13, color: kMute, height: 1.5),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: ctrl,
              decoration: InputDecoration(
                labelText: 'API Base URL',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(kRadiusSm),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(kRadiusSm),
                  borderSide: const BorderSide(color: kBlue, width: 2),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              setCustomApiBase(null);
              Navigator.pop(ctx);
              setState(() => _reloadTick++);
            },
            child: const Text('Mặc định'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(128, 44)),
            onPressed: () {
              setCustomApiBase(ctrl.text);
              Navigator.pop(ctx);
              setState(() => _reloadTick++);
            },
            child: const Text('Lưu & tải lại'),
          ),
        ],
      ),
    ).whenComplete(ctrl.dispose);
  }

  @override
  Widget build(BuildContext context) {
    final Widget body;
    switch (_tab) {
      case 0:
        body = ExamListView(
          key: ValueKey('home-$_reloadTick'),
          header: const _HomeHeroHeader(),
        );
        break;
      case 1:
        body = ExamListView(key: ValueKey('exams-$_reloadTick'));
        break;
      case 2:
        body = const _HistoryTab();
        break;
      case 3:
        body = const _LatestResultTab();
        break;
      default:
        body = _ProfileTab(onConfigureServer: _openServerConfig);
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_tab]),
        actions: [
          IconButton(
            tooltip: 'Cấu hình máy chủ',
            onPressed: _openServerConfig,
            icon: const Icon(Icons.dns_outlined, color: kBlue),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: body,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Trang chủ',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book_rounded),
            label: 'Đề thi',
          ),
          NavigationDestination(
            icon: Icon(Icons.history),
            selectedIcon: Icon(Icons.history_rounded),
            label: 'Lịch sử',
          ),
          NavigationDestination(
            icon: Icon(Icons.emoji_events_outlined),
            selectedIcon: Icon(Icons.emoji_events_rounded),
            label: 'Kết quả',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Cá nhân',
          ),
        ],
      ),
    );
  }
}

class _HomeHeroHeader extends StatelessWidget {
  const _HomeHeroHeader();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<ResultRecord>>(
      valueListenable: AppState.history,
      builder: (context, list, _) {
        final avgText = list.isEmpty
            ? '—'
            : '${(list.map((r) => r.percent).reduce((a, b) => a + b) / list.length).toStringAsFixed(0)}%';
        return Padding(
          padding: const EdgeInsets.only(bottom: 18),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [kNavy, kBlue],
              ),
              borderRadius: BorderRadius.circular(kRadius),
              boxShadow: const [
                BoxShadow(color: Color(0x2E7C3AED), blurRadius: 16, offset: Offset(0, 6)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Xin chào, ${AppState.studentName}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'MSSV: ${AppState.studentId}  ·  Lớp ${AppState.studentClass}',
                  style: const TextStyle(color: Color(0xFFEDE9FE), fontSize: 13),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _HeroStat(label: 'Lượt đã thi', value: '${list.length}'),
                    const SizedBox(width: 10),
                    _HeroStat(label: 'Tỉ lệ đúng TB', value: avgText),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(kRadiusSm),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              label,
              style: const TextStyle(color: Color(0xFFEDE9FE), fontSize: 11),
            ),
          ],
        ),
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
            const Icon(Icons.inbox_outlined, size: 56, color: Color(0xFFCBD5E1)),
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
            const SizedBox(height: 16),
            Center(
              child: Container(
                width: 170,
                height: 170,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [kNavy, kBlue],
                  ),
                  boxShadow: [
                    BoxShadow(color: Color(0x337C3AED), blurRadius: 20, offset: Offset(0, 8)),
                  ],
                ),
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
            const SizedBox(height: 14),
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
  const _ProfileTab({required this.onConfigureServer});

  final VoidCallback onConfigureServer;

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
                child: Text('QB',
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
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: cardDeco(),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: kMutedBg,
                  borderRadius: BorderRadius.circular(kRadiusSm),
                ),
                child: const Icon(Icons.dns_rounded, color: kBlue),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Máy chủ Backend',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                    Text(apiBase, style: const TextStyle(color: kMute, fontSize: 12)),
                  ],
                ),
              ),
              TextButton(onPressed: onConfigureServer, child: const Text('Đổi')),
            ],
          ),
        ),
        const SizedBox(height: 20),
        OutlinedButton(
          style: OutlinedButton.styleFrom(
            foregroundColor: kBad,
            side: const BorderSide(color: kBad),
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
