import json
import os
import shutil
import tempfile
from collections import Counter
from datetime import UTC, datetime

from fastapi import APIRouter, File, HTTPException, Query, UploadFile
from pydantic import BaseModel
from sqlmodel import select

from app.api.deps import SessionDep
from app.docx_parser import parse_docx
from app.exam_models import (
    Attempt,
    AttemptAnswer,
    Exam,
    ExamDraft,
    Option,
    Passage,
    Question,
)

router = APIRouter(prefix="/exams", tags=["exams"])


class SubmitBody(BaseModel):
    student_id: str
    answers: dict[int, int | None]  # QuestionNo -> OptionIndex (0-3) hoặc None


def _now() -> datetime:
    return datetime.now(UTC)


@router.post("/upload")
def upload_exam(session: SessionDep, file: UploadFile = File(...)):
    """Giáo viên upload đề .docx. Chưa publish cho đến khi gọi /publish."""
    if not file.filename or not file.filename.lower().endswith(".docx"):
        raise HTTPException(status_code=400, detail="Chỉ nhận file .docx")
    tmp = tempfile.NamedTemporaryFile(suffix=".docx", delete=False)
    try:
        shutil.copyfileobj(file.file, tmp)
        tmp.close()
        data, errors = parse_docx(tmp.name)
    finally:
        tmp.close()
        os.unlink(tmp.name)
    if errors:
        raise HTTPException(status_code=422, detail=errors)

    exam = Exam(
        Title=f"Đề TOEIC Reading - {data['student_id']}",
        DurationMinutes=75,
        IsPublished=False,
        CreatedAt=_now(),
    )
    session.add(exam)
    session.flush()

    passage_ids = []
    for p in data["passages"]:
        ps = Passage(ExamId=exam.ExamId, Body=p["body"])
        session.add(ps)
        session.flush()
        passage_ids.append(ps.PassageId)

    for q in data["questions"]:
        pid = (
            passage_ids[q["passage_index"]]
            if q["passage_index"] is not None
            else None
        )
        qq = Question(
            ExamId=exam.ExamId,
            PassageId=pid,
            QuestionNo=q["no"],
            QuestionText=q["text"],
            CorrectIndex=q["correct"],
            Hint=q["hint"],
            Part=q["part"],
            AllowPermuteQ=bool(q.get("perm_q", False)),
            AllowPermuteA=bool(q.get("perm_a", False)),
        )
        session.add(qq)
        session.flush()
        for i, text in enumerate(q["options"]):
            session.add(Option(QuestionId=qq.QuestionId, OptionIndex=i, Text=text))

    session.commit()
    return {"exam_id": exam.ExamId, "questions": len(data["questions"])}



class ExamEdit(BaseModel):
    title: str | None = None
    duration_minutes: int | None = None


class QuestionEdit(BaseModel):
    correct_index: int | None = None
    hint: str | None = None
    text: str | None = None
    options: list[str] | None = None


class DraftBody(BaseModel):
    student_id: str
    answers: dict[int, int | None]


@router.get("/admin/all")
def admin_list(session: SessionDep):
    exams = session.exec(select(Exam).order_by(Exam.ExamId.desc())).all()
    return [
        {
            "exam_id": e.ExamId,
            "title": e.Title,
            "published": e.IsPublished,
            "duration_minutes": e.DurationMinutes,
        }
        for e in exams
    ]


@router.get("/admin/{exam_id}/preview")
def admin_preview(exam_id: int, session: SessionDep):
    exam = session.get(Exam, exam_id)
    if not exam:
        raise HTTPException(status_code=404, detail="Không tìm thấy đề")
    passages = {
        p.PassageId: p.Body
        for p in session.exec(select(Passage).where(Passage.ExamId == exam_id)).all()
    }
    questions = session.exec(
        select(Question).where(Question.ExamId == exam_id).order_by(Question.QuestionNo)
    ).all()
    options = session.exec(
        select(Option).where(Option.QuestionId.in_([q.QuestionId for q in questions]))
    ).all() if questions else []
    opts: dict[int, list[str]] = {}
    for o in sorted(options, key=lambda x: x.OptionIndex):
        opts.setdefault(o.QuestionId, []).append(o.Text)
    return {
        "exam_id": exam.ExamId,
        "title": exam.Title,
        "duration_minutes": exam.DurationMinutes,
        "published": exam.IsPublished,
        "questions": [
            {
                "question_id": q.QuestionId,
                "no": q.QuestionNo,
                "part": q.Part,
                "passage": passages.get(q.PassageId),
                "text": q.QuestionText,
                "options": opts.get(q.QuestionId, []),
                "correct_index": q.CorrectIndex,
                "hint": q.Hint,
                "perm_q": bool(q.AllowPermuteQ),
                "perm_a": bool(q.AllowPermuteA),
            }
            for q in questions
        ],
    }


@router.put("/admin/{exam_id}")
def admin_edit_exam(exam_id: int, body: ExamEdit, session: SessionDep):
    exam = session.get(Exam, exam_id)
    if not exam:
        raise HTTPException(status_code=404, detail="Không tìm thấy đề")
    if body.title is not None:
        cleaned = body.title.strip()
        if not cleaned:
            raise HTTPException(status_code=422, detail="Tên đề không được để trống")
        exam.Title = cleaned
    if body.duration_minutes is not None:
        if not 5 <= body.duration_minutes <= 180:
            raise HTTPException(
                status_code=422, detail="Thời gian làm bài phải từ 5 đến 180 phút"
            )
        exam.DurationMinutes = body.duration_minutes
    session.add(exam)
    session.commit()
    return {
        "ok": True,
        "exam_id": exam.ExamId,
        "title": exam.Title,
        "duration_minutes": exam.DurationMinutes,
    }


@router.put("/admin/question/{question_id}")
def admin_edit_question(question_id: int, body: QuestionEdit, session: SessionDep):
    q = session.get(Question, question_id)
    if not q:
        raise HTTPException(status_code=404, detail="Không tìm thấy câu hỏi")
    if body.correct_index is not None:
        if not 0 <= body.correct_index <= 3:
            raise HTTPException(status_code=422, detail="Đáp án phải từ 0 đến 3")
        q.CorrectIndex = body.correct_index
    if body.hint is not None:
        q.Hint = body.hint
    if body.text is not None:
        q.QuestionText = body.text
    if body.options is not None:
        if len(body.options) != 4 or any(not o.strip() for o in body.options):
            raise HTTPException(
                status_code=422, detail="Cần đủ 4 đáp án A, B, C, D không rỗng"
            )
        existing_opts = session.exec(
            select(Option).where(Option.QuestionId == question_id)
        ).all()
        by_idx = {o.OptionIndex: o for o in existing_opts}
        for i, txt in enumerate(body.options):
            if i in by_idx:
                by_idx[i].Text = txt.strip()
                session.add(by_idx[i])
            else:
                session.add(Option(QuestionId=question_id, OptionIndex=i, Text=txt.strip()))
    session.add(q)
    session.commit()
    return {"ok": True}


@router.delete("/admin/{exam_id}")
def admin_delete_exam(exam_id: int, session: SessionDep):
    exam = session.get(Exam, exam_id)
    if not exam:
        raise HTTPException(status_code=404, detail="Không tìm thấy đề")
    attempts = session.exec(select(Attempt).where(Attempt.ExamId == exam_id)).all()
    for a in attempts:
        for aa in session.exec(
            select(AttemptAnswer).where(AttemptAnswer.AttemptId == a.AttemptId)
        ).all():
            session.delete(aa)
        session.delete(a)
    qs = session.exec(select(Question).where(Question.ExamId == exam_id)).all()
    for q in qs:
        for o in session.exec(select(Option).where(Option.QuestionId == q.QuestionId)).all():
            session.delete(o)
    session.flush()
    for q in qs:
        session.delete(q)
    session.flush()
    for p in session.exec(select(Passage).where(Passage.ExamId == exam_id)).all():
        session.delete(p)
    session.flush()
    session.delete(exam)
    session.commit()
    return {"deleted": exam_id}


@router.get("")
def list_exams(session: SessionDep):
    exams = session.exec(
        select(Exam).where(Exam.IsPublished == True)  # noqa: E712
    ).all()
    counts = Counter(
        q.ExamId
        for q in session.exec(
            select(Question).where(Question.ExamId.in_([e.ExamId for e in exams]))
        ).all()
    ) if exams else Counter()
    return [
        {
            "exam_id": e.ExamId,
            "title": e.Title,
            "duration_minutes": e.DurationMinutes,
            "question_count": counts.get(e.ExamId, 0),
        }
        for e in exams
    ]


@router.get("/{exam_id}")
def get_exam(exam_id: int, session: SessionDep):
    """Trả đề cho sinh viên. Không trả đáp án đúng và gợi ý."""
    exam = session.get(Exam, exam_id)
    if not exam or not exam.IsPublished:
        raise HTTPException(status_code=404, detail="Không tìm thấy đề")
    passages = session.exec(select(Passage).where(Passage.ExamId == exam_id)).all()
    questions = session.exec(
        select(Question).where(Question.ExamId == exam_id).order_by(Question.QuestionNo)
    ).all()
    options = session.exec(
        select(Option).where(Option.QuestionId.in_([q.QuestionId for q in questions]))
    ).all() if questions else []
    opts_by_q: dict[int, list[str]] = {}
    for o in sorted(options, key=lambda x: x.OptionIndex):
        opts_by_q.setdefault(o.QuestionId, []).append(o.Text)
    return {
        "exam_id": exam.ExamId,
        "title": exam.Title,
        "duration_minutes": exam.DurationMinutes,
        "passages": [{"passage_id": p.PassageId, "body": p.Body} for p in passages],
        "questions": [
            {
                "no": q.QuestionNo,
                "part": q.Part,
                "passage_id": q.PassageId,
                "text": q.QuestionText,
                "options": opts_by_q.get(q.QuestionId, []),
                "perm_q": bool(q.AllowPermuteQ),
                "perm_a": bool(q.AllowPermuteA),
            }
            for q in questions
        ],
    }


@router.post("/{exam_id}/publish")
def publish_exam(exam_id: int, session: SessionDep):
    exam = session.get(Exam, exam_id)
    if not exam:
        raise HTTPException(status_code=404, detail="Không tìm thấy đề")
    exam.IsPublished = True
    session.add(exam)
    session.commit()
    return {"exam_id": exam_id, "published": True}


@router.get("/{exam_id}/draft")
def get_draft(exam_id: int, student_id: str = Query(...), session: SessionDep = ...):  # type: ignore[assignment]
    """Lấy bài làm nháp đã lưu tạm (nếu có)."""
    d = session.get(ExamDraft, (exam_id, student_id))
    if not d:
        return {"answers": {}, "updated_at": None}
    try:
        raw = json.loads(d.AnswersJson or "{}")
    except Exception:
        raw = {}
    return {
        "answers": raw,
        "updated_at": d.UpdatedAt.isoformat() if d.UpdatedAt else None,
    }


@router.put("/{exam_id}/draft")
def save_draft(exam_id: int, body: DraftBody, session: SessionDep):
    """Lưu tạm đáp án sinh viên đang chọn (tự động lưu nháp)."""
    exam = session.get(Exam, exam_id)
    if not exam or not exam.IsPublished:
        raise HTTPException(status_code=404, detail="Không tìm thấy đề")
    now = _now()
    payload = {str(k): v for k, v in body.answers.items() if v is not None}
    d = session.get(ExamDraft, (exam_id, body.student_id))
    if d:
        d.AnswersJson = json.dumps(payload)
        d.UpdatedAt = now
    else:
        d = ExamDraft(
            ExamId=exam_id,
            StudentId=body.student_id,
            AnswersJson=json.dumps(payload),
            UpdatedAt=now,
        )
    session.add(d)
    session.commit()
    return {"ok": True, "saved_count": len(payload), "updated_at": now.isoformat()}


@router.post("/{exam_id}/submit")
def submit_exam(exam_id: int, body: SubmitBody, session: SessionDep):
    exam = session.get(Exam, exam_id)
    if not exam or not exam.IsPublished:
        raise HTTPException(status_code=404, detail="Không tìm thấy đề")
    questions = session.exec(select(Question).where(Question.ExamId == exam_id)).all()
    now = _now()
    attempt = Attempt(
        ExamId=exam_id,
        StudentId=body.student_id,
        StartedAt=now,
        SubmittedAt=now,
    )
    session.add(attempt)
    session.flush()

    score = 0
    results = []
    for q in sorted(questions, key=lambda x: x.QuestionNo):
        sel = body.answers.get(q.QuestionNo)
        ok = sel is not None and sel == q.CorrectIndex
        if ok:
            score += 1
        results.append(
            {
                "no": q.QuestionNo,
                "selected": sel,
                "correct": q.CorrectIndex,
                "is_correct": ok,
                "hint": q.Hint,
            }
        )
        session.add(
            AttemptAnswer(
                AttemptId=attempt.AttemptId,
                QuestionNo=q.QuestionNo,
                SelectedIndex=sel,
            )
        )
    attempt.Score = score
    # Xóa bản nháp sau khi đã nộp bài thành công
    draft = session.get(ExamDraft, (exam_id, body.student_id))
    if draft:
        session.delete(draft)
    session.commit()
    return {
        "attempt_id": attempt.AttemptId,
        "score": score,
        "total": len(questions),
        "results": results,
    }


@router.get("/{exam_id}/stats")
def exam_stats(exam_id: int, session: SessionDep):
    """Thống kê: số lượt làm, điểm trung bình, phân bố điểm và top 10 câu sai."""
    attempts = session.exec(select(Attempt).where(Attempt.ExamId == exam_id)).all()
    questions = session.exec(select(Question).where(Question.ExamId == exam_id)).all()
    correct = {q.QuestionNo: q.CorrectIndex for q in questions}
    answers = session.exec(
        select(AttemptAnswer)
        .join(Attempt, Attempt.AttemptId == AttemptAnswer.AttemptId)
        .where(Attempt.ExamId == exam_id)
    ).all()
    wrong: Counter[int] = Counter()
    for a in answers:
        if a.SelectedIndex != correct.get(a.QuestionNo):
            wrong[a.QuestionNo] += 1
    scores = [a.Score for a in attempts if a.Score is not None]
    buckets = {"0-20": 0, "21-40": 0, "41-60": 0, "61-80": 0, "81-100": 0}
    for s in scores:
        if s <= 20:
            buckets["0-20"] += 1
        elif s <= 40:
            buckets["21-40"] += 1
        elif s <= 60:
            buckets["41-60"] += 1
        elif s <= 80:
            buckets["61-80"] += 1
        else:
            buckets["81-100"] += 1
    return {
        "attempts": len(attempts),
        "avg_score": round(sum(scores) / len(scores), 1) if scores else None,
        "score_distribution": [
            {"range": k, "count": v} for k, v in buckets.items()
        ],
        "top_missed": [
            {"question_no": no, "wrong_count": c} for no, c in wrong.most_common(10)
        ],
    }
