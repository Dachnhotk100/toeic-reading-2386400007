import 'package:flutter/material.dart';

import 'api.dart';
import 'common.dart';
import 'exam_screen.dart';

/// Danh sách đề đã xuất bản. Dùng ở tab Trang chủ và tab Đề thi.
class ExamListView extends StatefulWidget {
  const ExamListView({super.key, this.header});

  final Widget? header;

  @override
  State<ExamListView> createState() => _ExamListViewState();
}

class _ExamListViewState extends State<ExamListView> {
  late Future<List<ExamInfo>> _future;
  bool _starting = false;

  @override
  void initState() {
    super.initState();
    _future = fetchExams();
  }

  Future<void> _reload() async {
    setState(() => _future = fetchExams());
    try {
      await _future;
    } catch (_) {}
  }

  Future<void> _openDetail(ExamInfo info) async {
    final ok = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(kRadiusLg)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(info.title,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 14),
              _InfoRow(Icons.help_outline, '${info.questionCount} câu hỏi (Part 5, 6, 7)'),
              _InfoRow(Icons.timer_outlined, 'Thời gian làm bài ${info.minutes} phút'),
              const _InfoRow(Icons.lock_clock_outlined,
                  'Hết giờ, bài làm được nộp tự động và khóa lại'),
              const _InfoRow(Icons.touch_app_outlined,
                  'Bấm lại đáp án đã chọn để bỏ chọn'),
              const _InfoRow(Icons.shuffle_rounded,
                  'Hỗ trợ hoán vị câu hỏi và đáp án theo cấu hình đề'),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Bắt đầu làm bài'),
              ),
              const SizedBox(height: 8),
              Center(
                child: TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Để sau'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (ok != true) return;
    setState(() => _starting = true);
    try {
      final exam = await fetchExam(info.id);
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ExamScreen(
            questions: exam.questions,
            examId: exam.id,
            studentId: AppState.studentId,
            duration: Duration(minutes: exam.minutes),
            title: exam.title,
          ),
        ),
      );
    } catch (err) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('Không tải được đề: $err'),
        ),
      );
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _reload,
      child: FutureBuilder<List<ExamInfo>>(
        future: _future,
        builder: (context, snap) {
          final children = <Widget>[
            if (widget.header != null) widget.header!,
            if (_starting)
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: LinearProgressIndicator(minHeight: 4),
              ),
          ];
          if (snap.connectionState != ConnectionState.done) {
            children.add(const Padding(
              padding: EdgeInsets.all(40),
              child: Center(child: CircularProgressIndicator()),
            ));
          } else if (snap.hasError) {
            children.add(Container(
              padding: const EdgeInsets.all(24),
              decoration: cardDeco(),
              child: Column(
                children: [
                  const Icon(Icons.cloud_off, size: 48, color: kMute),
                  const SizedBox(height: 8),
                  Text(
                    'Không kết nối được máy chủ.\nHãy kiểm tra server đang chạy.\n${snap.error}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: kMute),
                  ),
                  const SizedBox(height: 14),
                  FilledButton(onPressed: _reload, child: const Text('Thử lại')),
                ],
              ),
            ));
          } else {
            final exams = snap.data ?? const <ExamInfo>[];
            if (exams.isEmpty) {
              children.add(const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: Text('Chưa có đề nào được xuất bản.')),
              ));
            }
            for (final e in exams) {
              children.add(_ExamCard(
                info: e,
                busy: _starting,
                onTap: () => _openDetail(e),
              ));
            }
          }
          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            children: children,
          );
        },
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 20, color: kBlue),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 15))),
        ],
      ),
    );
  }
}

class _ExamCard extends StatelessWidget {
  const _ExamCard({required this.info, required this.busy, required this.onTap});

  final ExamInfo info;
  final bool busy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: cardDeco(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: kMutedBg,
                  borderRadius: BorderRadius.circular(kRadiusSm),
                ),
                child: const Icon(Icons.menu_book_rounded, color: kBlue),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(info.title,
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _Pill(Icons.help_outline, '${info.questionCount} câu'),
              _Pill(Icons.timer_outlined, '${info.minutes} phút'),
              const _Pill(Icons.layers_outlined, 'Part 5, 6, 7'),
            ],
          ),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: busy ? null : onTap,
            child: const Text('Xem đề và bắt đầu'),
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: kBlueSoft,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFDDD6FE)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: kBlue),
          const SizedBox(width: 5),
          Text(
            text,
            style: const TextStyle(
              color: kNavy,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
