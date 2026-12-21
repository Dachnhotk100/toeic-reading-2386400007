import 'exam_screen.dart';
import 'toeic_part5.dart';
import 'toeic_part6.dart';
import 'toeic_part7a.dart';
import 'toeic_part7b.dart';
import 'toeic_part7c.dart';

/// Toàn bộ 200 câu TOEIC Reading (đề "Reading v04"): Part 5, 6, 7.
final List<Question> toeicAll = [
  ...toeicPart5,
  ...toeicPart6,
  ...toeicPart7a,
  ...toeicPart7b,
  ...toeicPart7c,
];
