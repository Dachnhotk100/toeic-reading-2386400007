import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import 'api.dart';
import 'common.dart';

/// Một câu hỏi TOEIC Reading (4 đáp án, có thể kèm bài đọc cho Part 6, 7).
class Question {
  const Question({
    required this.no,
    required this.text,
    required this.options,
    required this.correct,
    this.passage,
    this.hint,
    this.permQ = false,
    this.permA = false,
    this.optionOrder,
  });

  final int no;
  final String text;
  final List<String> options;
  final int correct; // chỉ số đáp án đúng gốc từ server (0 = A, 1 = B, ...)
  /// Bài đọc đi kèm (Part 6, 7). Các câu cùng bài đọc dùng chung một chuỗi.
  final String? passage;

  /// Gợi ý (chỉ có sau khi nộp bài và server trả kết quả).
  final String? hint;

  /// Cho phép hoán vị vị trí câu hỏi (từ tag [MASV_HOANVICAUHOI]).
  final bool permQ;

  /// Cho phép hoán vị thứ tự đáp án (từ tag [MASV_HOANVICAUTRALOI]).
  final bool permA;

  /// Ánh xạ vị trí hiển thị -> chỉ số đáp án gốc trên server.
  final List<int>? optionOrder;

  int origIndexAt(int displayIndex) =>
      optionOrder == null ? displayIndex : optionOrder![displayIndex];

  Question withOptionOrder(List<int> order) => Question(
        no: no,
        text: text,
        options: options,
        correct: correct,
        passage: passage,
        hint: hint,
        permQ: permQ,
        permA: permA,
        optionOrder: order,
      );

  Question withResult(int correct, String? hint) => Question(
        no: no,
        text: text,
        options: options,
        correct: correct,
        passage: passage,
        hint: hint,
        permQ: permQ,
        permA: permA,
        optionOrder: optionOrder,
      );
}

/// Dữ liệu mẫu để chạy thử khi không có server.
const List<Question> sampleQuestions = [
  Question(
    no: 101,
    text: 'Ms. Durkin asked for volunteers to help ______ with the employee fitness program.',
    options: ['she', 'her', 'hers', 'herself'],
    correct: 3,
  ),
  Question(
    no: 102,
    text: 'The report must be submitted ______ Friday afternoon.',
    options: ['by', 'until', 'since', 'during'],
    correct: 0,
  ),
  Question(
    no: 103,
    text: 'The new software is ______ compatible with older computers.',
    options: ['not', 'nor', 'none', 'never'],
    correct: 0,
  ),
  Question(
    no: 104,
    text: 'Please ______ your contact information before the form can be processed.',
    options: ['update', 'updated', 'updating', 'updates'],
    correct: 0,
  ),
];

const Duration examDuration = Duration(minutes: 75);

// ============================================================================
// MÀN HÌNH LÀM BÀI
// ============================================================================
class ExamScreen extends StatefulWidget {
  const ExamScreen({
    super.key,
    this.questions = sampleQuestions,
    this.examId,
    this.studentId = '',
    this.duration,
    this.title,
  });

  final List<Question> questions;
  final int? examId; // null = dữ liệu mẫu, không nộp lên server
  final String studentId;
  final Duration? duration;
  final String? title;

  @override
  State<ExamScreen> createState() => _ExamScreenState();
}

class _ExamScreenState extends State<ExamScreen> {
  late final List<Question> _questions;
  late final Duration _total;
  late Duration _remaining;
  Timer? _timer;
  Timer? _draftTimer;
  bool _dirty = false;
  bool _locked = false; // khóa chọn đáp án khi đã nộp hoặc hết giờ
  bool _submitting = false;
  int _index = 0;
  final Set<int> _warnedAt = {}; // các mốc (phút) đã cảnh báo
  final Set<int> _marked = {}; // câu đánh dấu xem lại
  // Đáp án đang chọn: số câu -> chỉ số đáp án GỐC trên server (null = chưa chọn)
  final Map<int, int?> _answers = {};

  /// Áp dụng tag HOANVICAUHOI và HOANVICAUTRALOI cho lượt làm bài hiện tại.
  static List<Question> _prepareQuestions(List<Question> source) {
    final rng = Random();
    final result = [
      for (final q in source)
        q.permA && q.options.length > 1
            ? q.withOptionOrder(
                List<int>.generate(q.options.length, (i) => i)..shuffle(rng),
              )
            : q,
    ];
    // Chỉ hoán vị các câu độc lập (không có bài đọc) có permQ == true
    final shuffleSlots = <int>[
      for (var i = 0; i < result.length; i++)
        if (result[i].permQ && result[i].passage == null) i,
    ];
    if (shuffleSlots.length > 1) {
      final pool = [for (final i in shuffleSlots) result[i]]..shuffle(rng);
      for (var k = 0; k < shuffleSlots.length; k++) {
        result[shuffleSlots[k]] = pool[k];
      }
    }
    return result;
  }

  @override
  void initState() {
    super.initState();
    _questions = _prepareQuestions(widget.questions);
    _total = widget.duration ?? examDuration;
    _remaining = _total;
    _timer = Timer.periodic(const Duration(seconds: 1), _tick);
    if (widget.examId != null && widget.studentId.trim().isNotEmpty) {
      _restoreDraft();
      _draftTimer = Timer.periodic(const Duration(seconds: 5), (_) => _autoSaveDraft());
    }
  }

  Future<void> _restoreDraft() async {
    try {
      final saved = await fetchExamDraft(widget.examId!, widget.studentId);
      if (!mounted || saved.isEmpty || _locked) return;
      setState(() {
        for (final e in saved.entries) {
          _answers.putIfAbsent(e.key, () => e.value);
        }
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: kNavy,
            content: Text('Đã khôi phục ${saved.length} câu làm dở trước đó.'),
          ),
        );
    } catch (_) {
      // Mất kết nối khi khôi phục thì bỏ qua để không gián đoạn làm bài
    }
  }

  Future<void> _autoSaveDraft() async {
    if (!_dirty || _locked || _submitting || widget.examId == null) return;
    _dirty = false;
    try {
      await saveExamDraft(widget.examId!, widget.studentId, _answers);
    } catch (_) {
      _dirty = true; // giữ cờ để thử lại ở chu kỳ sau
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _draftTimer?.cancel();
    super.dispose();
  }

  void _tick(Timer t) {
    if (!mounted) return;
    if (_remaining.inSeconds <= 1) {
      _timer?.cancel();
      setState(() => _remaining = Duration.zero);
      _finish(auto: true);
      return;
    }
    setState(() => _remaining -= const Duration(seconds: 1));
    for (final m in const [15, 5]) {
      if (_remaining.inSeconds <= m * 60 && _warnedAt.add(m)) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              behavior: SnackBarBehavior.floating,
              backgroundColor: m <= 5 ? kBad : kWarn,
              content: Text('Còn $m phút! Hãy kiểm tra lại bài làm.'),
            ),
          );
        break;
      }
    }
  }

  void _toggleAnswer(int no, int index) {
    if (_locked) return;
    setState(() {
      // Bấm lại đáp án đang chọn để bỏ chọn
      _answers[no] = _answers[no] == index ? null : index;
      _dirty = true;
    });
  }

  int get _answeredCount => _answers.values.where((v) => v != null).length;

  Future<void> _confirmSubmit() async {
    if (_locked) return;
    final answered = _answeredCount;
    final unanswered = _questions.length - answered;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadiusLg)),
        title: const Text('Nộp bài?', style: TextStyle(fontWeight: FontWeight.w800)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Đã trả lời: $answered câu', style: const TextStyle(fontSize: 15)),
            const SizedBox(height: 4),
            Text(
              'Chưa trả lời: $unanswered câu',
              style: TextStyle(
                fontSize: 15,
                fontWeight: unanswered > 0 ? FontWeight.w700 : FontWeight.w400,
                color: unanswered > 0 ? kBad : kNavy,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Sau khi nộp bạn không thể sửa bài.',
              style: TextStyle(color: kMute, fontSize: 13),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Làm tiếp'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(120, 44)),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Nộp bài'),
          ),
        ],
      ),
    );
    if (ok == true) await _finish();
  }

  Future<void> _finish({bool auto = false}) async {
    if (_submitting) return;
    _timer?.cancel();
    _draftTimer?.cancel();
    setState(() {
      _locked = true;
      _submitting = true;
    });
    if (auto) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text('Hết giờ! Bài làm đã được thu tự động.'),
          ),
        );
    }
    var questions = _questions;
    final examId = widget.examId;
    if (examId != null) {
      try {
        final res = await submitExam(examId, widget.studentId, _answers);
        questions = [
          for (final q in _questions)
            if (res[q.no] != null)
              q.withResult(res[q.no]!.correct, res[q.no]!.hint)
            else
              q,
        ];
      } catch (err) {
        if (!mounted) return;
        setState(() {
          _submitting = false;
          // Hết giờ thì vẫn giữ khóa chọn đáp án, chỉ cho phép bấm nộp lại
          if (!auto) _locked = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text('Nộp bài thất bại: $err. Bấm "Nộp bài" để thử lại.'),
          ),
        );
        return;
      }
    }
    if (!mounted) return;
    final answers = Map<int, int?>.of(_answers);
    final used = _total - _remaining;
    var correct = 0, wrong = 0, skipped = 0;
    for (final q in questions) {
      final a = answers[q.no];
      if (a == null) {
        skipped++;
      } else if (a == q.correct) {
        correct++;
      } else {
        wrong++;
      }
    }
    AppState.addResult(ResultRecord(
      title: widget.title ?? 'Thi TOEIC Reading',
      correct: correct,
      wrong: wrong,
      skipped: skipped,
      used: used,
      at: DateTime.now(),
    ));
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ResultScreen(
          title: widget.title ?? 'Thi TOEIC Reading',
          questions: questions,
          answers: answers,
          used: used,
        ),
      ),
    );
  }

  void _openNavigator() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(kRadiusLg)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Bảng câu hỏi',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 14),
              Flexible(
                child: SingleChildScrollView(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (var i = 0; i < _questions.length; i++)
                        _navCell(ctx, i),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Wrap(
                spacing: 14,
                runSpacing: 6,
                children: [
                  _Legend(color: kBlue, text: 'Đã trả lời'),
                  _Legend(color: kLine, text: 'Chưa trả lời'),
                  _Legend(color: kWarn, text: 'Đánh dấu xem lại'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navCell(BuildContext ctx, int i) {
    final q = _questions[i];
    final answered = _answers[q.no] != null;
    final marked = _marked.contains(q.no);
    final current = i == _index;
    Color bg = kLine;
    Color fg = kNavy;
    if (marked) {
      bg = kWarn;
    } else if (answered) {
      bg = kBlue;
      fg = Colors.white;
    }
    return InkWell(
      borderRadius: BorderRadius.circular(kRadiusSm),
      onTap: () {
        Navigator.pop(ctx);
        setState(() => _index = i);
      },
      child: Container(
        width: 44,
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(kRadiusSm),
          border: current ? Border.all(color: kNavy, width: 2) : null,
        ),
        child: Text(
          '${q.no}',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: fg),
        ),
      ),
    );
  }

  ButtonStyle _outline({Color bg = Colors.white}) => OutlinedButton.styleFrom(
        backgroundColor: bg,
        minimumSize: const Size.fromHeight(48),
        foregroundColor: kNavy,
        side: const BorderSide(color: Color(0xFFCBD5E1)),
        padding: const EdgeInsets.symmetric(horizontal: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadius)),
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
      );

  @override
  Widget build(BuildContext context) {
    final total = _questions.length;
    if (total == 0) {
      return const Scaffold(body: Center(child: Text('Đề chưa có câu hỏi.')));
    }
    final q = _questions[_index];
    final selected = _answers[q.no];
    final lowTime = _remaining.inMinutes < 5;
    final marked = _marked.contains(q.no);

    return PopScope(
      canPop: false,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          titleSpacing: 20,
          title: Text('Câu ${_index + 1} / $total'),
          actions: [
            Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: lowTime ? kBadSoft : kBlueSoft,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                fmtDuration(_remaining),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: lowTime ? kBad : kBlue,
                ),
              ),
            ),
            IconButton(
              tooltip: 'Bảng câu hỏi',
              onPressed: _openNavigator,
              icon: const Icon(Icons.grid_view_rounded),
            ),
            const SizedBox(width: 4),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(6),
            child: LinearProgressIndicator(
              minHeight: 6,
              value: _answeredCount / total,
              backgroundColor: kLine,
              color: kBlue,
            ),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: kBlueSoft,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'PART ${partOf(q.no)}',
                    style: const TextStyle(
                      color: kBlue,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text('Câu ${q.no}', style: const TextStyle(color: kMute)),
                const Spacer(),
                if (marked) const Icon(Icons.flag_rounded, color: kWarn, size: 22),
              ],
            ),
            const SizedBox(height: 14),
            if (q.passage != null) ...[
              Container(
                width: double.infinity,
                constraints: const BoxConstraints(maxHeight: 240),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: kMutedBg,
                  borderRadius: BorderRadius.circular(kRadius),
                  border: Border.all(color: const Color(0xFFDDD6FE)),
                ),
                child: SingleChildScrollView(
                  child: Text(
                    q.passage!,
                    style: const TextStyle(fontSize: 14, height: 1.5, color: kMute),
                  ),
                ),
              ),
              const SizedBox(height: 14),
            ],
            if (q.text.isNotEmpty)
              Text(
                q.text,
                style: const TextStyle(fontSize: 18, height: 1.5, fontWeight: FontWeight.w600),
              ),
            const SizedBox(height: 14),
            for (var j = 0; j < q.options.length; j++)
              _OptionTile(
                label: String.fromCharCode(65 + j),
                text: q.options[q.origIndexAt(j)],
                selected: selected == q.origIndexAt(j),
                enabled: !_locked,
                onTap: () => _toggleAnswer(q.no, q.origIndexAt(j)),
              ),
            const SizedBox(height: 4),
            const Text(
              'Bấm lại đáp án đã chọn để bỏ chọn.',
              style: TextStyle(color: kMute, fontSize: 12),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: kLine)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: _outline(),
                        onPressed: _index == 0 ? null : () => setState(() => _index--),
                        child: const Text('Câu trước'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        style: _outline(bg: marked ? kWarnSoft : Colors.white),
                        onPressed: _locked
                            ? null
                            : () => setState(() {
                                  if (!_marked.add(q.no)) _marked.remove(q.no);
                                }),
                        child: Text(marked ? 'Bỏ đánh dấu' : 'Đánh dấu'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        style: _outline(),
                        onPressed:
                            _index >= total - 1 ? null : () => setState(() => _index++),
                        child: const Text('Câu sau'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: kNavy),
                  onPressed: _submitting
                      ? null
                      : (_locked ? () => _finish(auto: true) : _confirmSubmit),
                  child: Text(_locked ? 'Gửi lại bài làm' : 'Nộp bài'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.text});

  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)),
        ),
        const SizedBox(width: 6),
        Text(text, style: const TextStyle(fontSize: 12, color: kMute)),
      ],
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.label,
    required this.text,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final String text;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(kRadius),
        onTap: enabled ? onTap : null,
        child: Container(
          constraints: const BoxConstraints(minHeight: 58),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? kBlueSoft : Colors.white,
            borderRadius: BorderRadius.circular(kRadius),
            border: Border.all(color: selected ? kBlue : kLine, width: selected ? 2 : 1),
          ),
          child: Row(
            children: [
              Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? kBlue : kLine,
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: selected ? Colors.white : kNavy,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(text, style: const TextStyle(fontSize: 16))),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// MÀN HÌNH KẾT QUẢ
// ============================================================================
class ResultScreen extends StatelessWidget {
  const ResultScreen({
    super.key,
    required this.questions,
    required this.answers,
    this.title = 'Thi TOEIC Reading',
    this.used = Duration.zero,
  });

  final List<Question> questions;
  final Map<int, int?> answers;
  final String title;
  final Duration used;

  @override
  Widget build(BuildContext context) {
    var correct = 0, wrong = 0, skipped = 0;
    final partCorrect = <int, int>{5: 0, 6: 0, 7: 0};
    final partTotal = <int, int>{5: 0, 6: 0, 7: 0};
    for (final q in questions) {
      final p = partOf(q.no);
      partTotal[p] = (partTotal[p] ?? 0) + 1;
      final a = answers[q.no];
      if (a == null) {
        skipped++;
      } else if (a == q.correct) {
        correct++;
        partCorrect[p] = (partCorrect[p] ?? 0) + 1;
      } else {
        wrong++;
      }
    }
    final total = questions.length;
    final percent = total == 0 ? 0.0 : correct / total * 100;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Kết quả bài thi'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(title,
              textAlign: TextAlign.center,
              style: const TextStyle(color: kMute, fontSize: 14)),
          const SizedBox(height: 16),
          Center(
            child: Container(
              width: 170,
              height: 170,
              decoration: const BoxDecoration(shape: BoxShape.circle, color: kBlue),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '$correct/$total',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 42,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Text(
                    'câu đúng',
                    style: TextStyle(color: Colors.white, fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              'Đạt ${percent.toStringAsFixed(0)}%  ·  Thời gian ${fmtDuration(used)}',
              style: const TextStyle(color: kMute, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              _StatCard(value: '$correct', label: 'Đúng', color: kOk),
              const SizedBox(width: 10),
              _StatCard(value: '$wrong', label: 'Sai', color: kBad),
              const SizedBox(width: 10),
              _StatCard(value: '$skipped', label: 'Bỏ qua', color: kMute),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: cardDeco(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Kết quả theo Part',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                for (final p in const [5, 6, 7])
                  if ((partTotal[p] ?? 0) > 0) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Part $p', style: const TextStyle(fontWeight: FontWeight.w600)),
                        Text('${partCorrect[p]}/${partTotal[p]}',
                            style: const TextStyle(color: kMute)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        minHeight: 10,
                        value: (partCorrect[p] ?? 0) / (partTotal[p] ?? 1),
                        backgroundColor: kLine,
                        color: kBlue,
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ReviewScreen(questions: questions, answers: answers),
              ),
            ),
            child: const Text('Xem lại đáp án'),
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              foregroundColor: kNavy,
              side: const BorderSide(color: Color(0xFFCBD5E1)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadius)),
              textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
            child: const Text('Về trang chủ'),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.value, required this.label, required this.color});

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: cardDeco(),
        child: Column(
          children: [
            Text(value,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: color)),
            Text(label, style: const TextStyle(color: kMute, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// XEM LẠI ĐÁP ÁN
// ============================================================================
class ReviewScreen extends StatefulWidget {
  const ReviewScreen({super.key, required this.questions, required this.answers});

  final List<Question> questions;
  final Map<int, int?> answers;

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  String _filter = 'all'; // all | right | wrong | skip

  String _statusOf(Question q) {
    final a = widget.answers[q.no];
    if (a == null) return 'skip';
    return a == q.correct ? 'right' : 'wrong';
  }

  @override
  Widget build(BuildContext context) {
    int count(String s) => widget.questions.where((q) => _statusOf(q) == s).length;
    final shown = widget.questions
        .where((q) => _filter == 'all' || _statusOf(q) == _filter)
        .toList();
    final chips = <List<String>>[
      ['all', 'Tất cả (${widget.questions.length})'],
      ['right', 'Đúng (${count('right')})'],
      ['wrong', 'Sai (${count('wrong')})'],
      ['skip', 'Bỏ qua (${count('skip')})'],
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Xem lại đáp án')),
      body: Column(
        children: [
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              children: [
                for (final c in chips)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(c[1]),
                      selected: _filter == c[0],
                      onSelected: (_) => setState(() => _filter = c[0]),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: shown.isEmpty
                ? const Center(child: Text('Không có câu nào.'))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: shown.length,
                    itemBuilder: (context, i) => _ReviewCard(
                      question: shown[i],
                      answer: widget.answers[shown[i].no],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.question, required this.answer});

  final Question question;
  final int? answer;

  @override
  Widget build(BuildContext context) {
    final String status;
    final Color color;
    if (answer == null) {
      status = 'Bỏ qua';
      color = kMute;
    } else if (answer == question.correct) {
      status = 'Đúng';
      color = kOk;
    } else {
      status = 'Sai';
      color = kBad;
    }
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: cardDeco(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Câu ${question.no}', style: const TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(width: 8),
              Text('Part ${partOf(question.no)}',
                  style: const TextStyle(color: kMute, fontSize: 12)),
              const Spacer(),
              Text(status, style: TextStyle(color: color, fontWeight: FontWeight.w800)),
            ],
          ),
          if (question.text.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(question.text, style: const TextStyle(fontSize: 15, height: 1.5)),
          ],
          const SizedBox(height: 8),
          for (var j = 0; j < question.options.length; j++) _optionRow(j),
          if (question.hint != null && question.hint!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: kWarnSoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text('Gợi ý: ${question.hint}',
                  style: const TextStyle(fontSize: 13, height: 1.5)),
            ),
          ],
        ],
      ),
    );
  }

  Widget _optionRow(int j) {
    final origIdx = question.origIndexAt(j);
    final isCorrect = origIdx == question.correct;
    final isChosen = origIdx == answer;
    Color bg = Colors.white;
    Color border = kLine;
    if (isCorrect) {
      bg = kOkSoft;
      border = kOk;
    } else if (isChosen) {
      bg = kBadSoft;
      border = kBad;
    }
    return Container(
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(kRadiusSm),
        border: Border.all(color: border),
      ),
      child: Row(
        children: [
          Text('${String.fromCharCode(65 + j)}.',
              style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(width: 8),
          Expanded(child: Text(question.options[origIdx])),
          if (isCorrect) const Icon(Icons.check_circle, color: kOk, size: 20),
          if (isChosen && !isCorrect) const Icon(Icons.cancel, color: kBad, size: 20),
        ],
      ),
    );
  }
}
