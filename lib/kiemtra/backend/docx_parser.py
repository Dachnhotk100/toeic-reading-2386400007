"""Đọc file .docx đề thi theo quy tắc tag và kiểm tra định dạng.

Mỗi đoạn có dạng: [MASV_LOẠI] nội dung
LOẠI: NOIDUNG | DAPAN | GOIY | HOANVICAUHOI | HOANVICAUTRALOI
"""
import re
from docx import Document

TAG_RE = re.compile(r"^\[(\d{10})_([A-Z]+)\]\s*(.*)$", re.S)
PASSAGE_RE = re.compile(r"^Câu (\d{3})–(\d{3}) \(bài đọc\):\s*(.*)$", re.S)
QUESTION_RE = re.compile(r"^(\d{3})\.\s*(.*)$", re.S)
OPTION_RE = re.compile(r"^\(([A-D])\)\s*(.*)$")
VALID_TYPES = {"NOIDUNG", "DAPAN", "GOIY", "HOANVICAUHOI", "HOANVICAUTRALOI"}
ANSWER_LETTER = {"A": 0, "B": 1, "C": 2, "D": 3}
REQUIRED_NUMBERS = list(range(101, 201))


def _part_of(no: int) -> int:
    if no <= 130:
        return 5
    if no <= 146:
        return 6
    return 7


def parse_docx(path: str):
    """Trả về (data, errors). Nếu errors không rỗng thì không được lưu."""
    errors: list[str] = []
    doc = Document(path)

    student_ids = set()
    kinds = {}  # (kind) -> list of (line_no, body)
    tagged = []  # (line_no, kind, body)
    for idx, p in enumerate(doc.paragraphs, start=1):
        text = p.text.strip()
        if not text:
            continue
        m = TAG_RE.match(text)
        if not m:
            if text.startswith("["):
                errors.append(f"Dòng {idx}: tag sai định dạng")
            continue
        student_ids.add(m.group(1))
        kind, body = m.group(2), m.group(3).strip()
        if kind not in VALID_TYPES:
            errors.append(f"Dòng {idx}: loại tag không hợp lệ ({kind})")
            continue
        tagged.append((idx, kind, body))

    if not tagged:
        return None, ["Không tìm thấy tag nào trong file"]
    if len(student_ids) != 1:
        errors.append(f"Mã sinh viên trong tag không thống nhất: {sorted(student_ids)}")
    student_id = next(iter(student_ids)) if student_ids else None

    # Gom các đoạn NOIDUNG: bài đọc và câu hỏi
    passages = []  # {"body": str}
    passage_for_question = {}
    questions = {}  # no -> {"text", "options": [..4], "passage_index"}
    current_passage = None
    for idx, kind, body in tagged:
        if kind != "NOIDUNG":
            continue
        pm = PASSAGE_RE.match(body)
        if pm:
            current_passage = len(passages)
            passages.append({"body": pm.group(3).strip(), "from": int(pm.group(1)), "to": int(pm.group(2))})
            continue
        qm = QUESTION_RE.match(body)
        if not qm:
            errors.append(f"Dòng {idx}: không nhận diện được câu hỏi")
            continue
        no = int(qm.group(1))
        rest = qm.group(2)
        # Tách phần đề và các đáp án (A)-(D), mỗi đáp án có thể nằm trên một dòng
        lines = [ln.strip() for ln in rest.split("\n") if ln.strip()]
        stem_lines, options = [], {}
        for ln in lines:
            om = OPTION_RE.match(ln)
            if om:
                options[om.group(1)] = om.group(2).strip()
            elif not options:
                stem_lines.append(ln)
            else:
                errors.append(f"Câu {no}: nội dung lạ sau đáp án: '{ln[:40]}'")
        if no in questions:
            errors.append(f"Câu {no}: bị trùng số câu")
        questions[no] = {
            "text": " ".join(stem_lines) or None,
            "options": [options.get(k) for k in "ABCD"],
            "passage_index": current_passage if _part_of(no) != 5 else None,
            "line": idx,
        }

    answers, hints, perm_q, perm_a = {}, {}, {}, {}
    for idx, kind, body in tagged:
        if kind == "DAPAN":
            m = re.match(r"^(\d{3}):\s*([A-D])$", body)
            if not m:
                errors.append(f"Dòng {idx}: đáp án không đúng dạng 'số: A-D'")
                continue
            answers[int(m.group(1))] = ANSWER_LETTER[m.group(2)]
        elif kind == "GOIY":
            m = re.match(r"^(\d{3}):\s*(.*)$", body, re.S)
            if not m:
                errors.append(f"Dòng {idx}: gợi ý không đúng dạng 'số: nội dung'")
                continue
            hints[int(m.group(1))] = m.group(2).strip()
        elif kind == "HOANVICAUHOI":
            m = re.match(r"^(\d{3}):\s*(CO|KHONG)$", body)
            if m:
                perm_q[int(m.group(1))] = m.group(2) == "CO"
        elif kind == "HOANVICAUTRALOI":
            m = re.match(r"^(\d{3}):\s*(CO|KHONG)$", body)
            if m:
                perm_a[int(m.group(1))] = m.group(2) == "CO"

    # Kiểm tra số câu và đầy đủ thông tin
    missing_q = [n for n in REQUIRED_NUMBERS if n not in questions]
    if missing_q:
        errors.append(f"Thiếu câu: {missing_q[:20]}{' ...' if len(missing_q) > 20 else ''}")
    extra_q = [n for n in questions if n not in REQUIRED_NUMBERS]
    if extra_q:
        errors.append(f"Số câu ngoài 101–200: {sorted(extra_q)[:20]}")

    for no in REQUIRED_NUMBERS:
        q = questions.get(no)
        if q is None:
            continue
        if any(o is None or o == "" for o in q["options"]):
            errors.append(f"Câu {no}: thiếu đáp án (A-D)")
        if no not in answers:
            errors.append(f"Câu {no}: thiếu tag DAPAN")
        if no not in hints:
            errors.append(f"Câu {no}: thiếu tag GOIY")
        if no not in perm_q:
            errors.append(f"Câu {no}: thiếu tag HOANVICAUHOI")
        if no not in perm_a:
            errors.append(f"Câu {no}: thiếu tag HOANVICAUTRALOI")
        if _part_of(no) != 5 and (q["passage_index"] is None):
            errors.append(f"Câu {no}: thiếu bài đọc (Part {_part_of(no)})")

    if errors:
        return None, errors

    data = {
        "student_id": student_id,
        "passages": [{"body": p["body"]} for p in passages],
        "questions": [
            {
                "no": no,
                "part": _part_of(no),
                "text": questions[no]["text"],
                "options": questions[no]["options"],
                "correct": answers[no],
                "hint": hints[no],
                "passage_index": questions[no]["passage_index"],
                "perm_q": perm_q[no],
                "perm_a": perm_a[no],
            }
            for no in REQUIRED_NUMBERS
        ],
    }
    return data, []
