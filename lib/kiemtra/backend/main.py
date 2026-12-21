import os
import shutil
import tempfile
from datetime import datetime

from fastapi import FastAPI, File, HTTPException, UploadFile
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel

from db import get_conn
from docx_parser import parse_docx

app = FastAPI(title="TOEIC Reading API")

# Cho phép Flutter Web (localhost, cổng ngẫu nhiên) gọi API
app.add_middleware(
    CORSMiddleware,
    allow_origin_regex=r"http://(localhost|127\.0\.0\.1)(:\d+)?",
    allow_methods=["*"],
    allow_headers=["*"],
)


class QuestionEdit(BaseModel):
    questionText: str | None = None
    correctIndex: int | None = None
    hint: str | None = None
    options: list[str] | None = None  # đúng 4 phần tử


class SubmitBody(BaseModel):
    studentId: str
    answers: dict[str, int | None]  # {"101": 2, "102": null, ...}


def _fetch_questions(cur, exam_id: int, with_answers: bool):
    cur.execute(
        """
        SELECT q.QuestionId, q.QuestionNo, q.Part, q.QuestionText, q.CorrectIndex, q.Hint,
               q.PassageId, p.Body
        FROM dbo.Questions q
        LEFT JOIN dbo.Passages p ON p.PassageId = q.PassageId
        WHERE q.ExamId = ?
        ORDER BY q.QuestionNo
        """,
        exam_id,
    )
    rows = cur.fetchall()
    cur.execute(
        """
        SELECT o.QuestionId, o.OptionIndex, o.Text
        FROM dbo.[Options] o
        JOIN dbo.Questions q ON q.QuestionId = o.QuestionId
        WHERE q.ExamId = ?
        ORDER BY o.QuestionId, o.OptionIndex
        """,
        exam_id,
    )
    opts = {}
    for qid, idx, text in cur.fetchall():
        opts.setdefault(qid, []).append(text)

    out = []
    for qid, no, part, text, correct, hint, pid, body in rows:
        item = {
            "questionId": qid,
            "questionNo": no,
            "part": part,
            "questionText": text,
            "options": opts.get(qid, []),
            "passageId": pid,
            "passageBody": body,
        }
        if with_answers:
            item["correctIndex"] = correct
            item["hint"] = hint
        out.append(item)
    return out


# ---------- Sinh viên ----------

@app.get("/exams")
def list_exams():
    conn = get_conn()
    try:
        cur = conn.cursor()
        cur.execute(
            """
            SELECT e.ExamId, e.Title, e.DurationMinutes,
                   (SELECT COUNT(*) FROM dbo.Questions q WHERE q.ExamId = e.ExamId) AS QuestionCount
            FROM dbo.Exams e
            WHERE e.IsPublished = 1
            ORDER BY e.ExamId
            """
        )
        return [
            {"id": r[0], "title": r[1], "durationMinutes": r[2], "questionCount": r[3]}
            for r in cur.fetchall()
        ]
    finally:
        conn.close()


@app.get("/exams/{exam_id}")
def get_exam(exam_id: int):
    conn = get_conn()
    try:
        cur = conn.cursor()
        cur.execute("SELECT Title, DurationMinutes, IsPublished FROM dbo.Exams WHERE ExamId = ?", exam_id)
        row = cur.fetchone()
        if row is None or not row[2]:
            raise HTTPException(404, "Đề không tồn tại hoặc chưa được xuất bản")
        return {
            "id": exam_id,
            "title": row[0],
            "durationMinutes": row[1],
            "questions": _fetch_questions(cur, exam_id, with_answers=False),
        }
    finally:
        conn.close()


@app.post("/exams/{exam_id}/submit")
def submit(exam_id: int, body: SubmitBody):
    conn = get_conn()
    try:
        cur = conn.cursor()
        cur.execute("SELECT IsPublished FROM dbo.Exams WHERE ExamId = ?", exam_id)
        row = cur.fetchone()
        if row is None or not row[0]:
            raise HTTPException(404, "Đề không tồn tại hoặc chưa được xuất bản")

        cur.execute("SELECT QuestionNo, CorrectIndex FROM dbo.Questions WHERE ExamId = ?", exam_id)
        correct_map = {no: c for no, c in cur.fetchall()}

        right = wrong = skipped = 0
        answer_rows = []
        for no_str, sel in body.answers.items():
            no = int(no_str)
            if no not in correct_map:
                continue
            answer_rows.append((no, sel))
        answered = {no for no, _ in answer_rows}
        for no, correct in correct_map.items():
            if no not in answered:
                answer_rows.append((no, None))
        for no, sel in answer_rows:
            if sel is None:
                skipped += 1
            elif sel == correct_map[no]:
                right += 1
            else:
                wrong += 1

        # Điểm: số câu đúng trên tổng số câu (thang 100 theo đề này)
        total = len(correct_map)
        score = right

        cur.execute(
            "INSERT INTO dbo.Attempts (ExamId, StudentId, StartedAt, SubmittedAt, Score) "
            "OUTPUT INSERTED.AttemptId VALUES (?, ?, SYSDATETIME(), SYSDATETIME(), ?)",
            exam_id, body.studentId, score,
        )
        attempt_id = cur.fetchone()[0]
        cur.executemany(
            "INSERT INTO dbo.AttemptAnswers (AttemptId, QuestionNo, SelectedIndex) VALUES (?, ?, ?)",
            [(attempt_id, no, sel) for no, sel in answer_rows],
        )
        conn.commit()
        return {
            "attemptId": attempt_id,
            "correct": right,
            "wrong": wrong,
            "skipped": skipped,
            "total": total,
            "score": score,
        }
    except HTTPException:
        conn.rollback()
        raise
    finally:
        conn.close()


# ---------- Giảng viên ----------

@app.post("/admin/exams/upload")
async def upload_exam(file: UploadFile = File(...)):
    if not file.filename.lower().endswith(".docx"):
        raise HTTPException(400, "Chỉ nhận file .docx")
    tmp_dir = tempfile.mkdtemp()
    tmp_path = os.path.join(tmp_dir, "upload.docx")
    try:
        with open(tmp_path, "wb") as f:
            shutil.copyfileobj(file.file, f)
        data, errors = parse_docx(tmp_path)
    finally:
        shutil.rmtree(tmp_dir, ignore_errors=True)

    if errors:
        # Sai định dạng: không lưu gì, trả về danh sách lỗi
        return {"ok": False, "errors": errors}

    conn = get_conn()
    try:
        cur = conn.cursor()
        title = f"{os.path.splitext(file.filename)[0]} ({data['student_id']})"
        cur.execute(
            "INSERT INTO dbo.Exams (Title, DurationMinutes, IsPublished, CreatedAt) "
            "OUTPUT INSERTED.ExamId VALUES (?, 75, 0, SYSDATETIME())",
            title,
        )
        exam_id = cur.fetchone()[0]

        passage_ids = []
        for p in data["passages"]:
            cur.execute(
                "INSERT INTO dbo.Passages (ExamId, Body) OUTPUT INSERTED.PassageId VALUES (?, ?)",
                exam_id, p["body"],
            )
            passage_ids.append(cur.fetchone()[0])

        for q in data["questions"]:
            pid = passage_ids[q["passage_index"]] if q["passage_index"] is not None else None
            cur.execute(
                """
                INSERT INTO dbo.Questions (ExamId, PassageId, QuestionNo, QuestionText, CorrectIndex, Hint, Part)
                OUTPUT INSERTED.QuestionId
                VALUES (?, ?, ?, ?, ?, ?, ?)
                """,
                exam_id, pid, q["no"], q["text"], q["correct"], q["hint"], q["part"],
            )
            qid = cur.fetchone()[0]
            cur.executemany(
                "INSERT INTO dbo.[Options] (QuestionId, OptionIndex, Text) VALUES (?, ?, ?)",
                [(qid, i, t) for i, t in enumerate(q["options"])],
            )
        conn.commit()
        return {"ok": True, "examId": exam_id, "questionCount": len(data["questions"])}
    except Exception:
        conn.rollback()
        raise
    finally:
        conn.close()


@app.put("/admin/questions/{question_id}")
def edit_question(question_id: int, body: QuestionEdit):
    conn = get_conn()
    try:
        cur = conn.cursor()
        cur.execute("SELECT QuestionId FROM dbo.Questions WHERE QuestionId = ?", question_id)
        if cur.fetchone() is None:
            raise HTTPException(404, "Không có câu hỏi này")
        if body.questionText is not None:
            cur.execute("UPDATE dbo.Questions SET QuestionText = ? WHERE QuestionId = ?", body.questionText, question_id)
        if body.correctIndex is not None:
            if not 0 <= body.correctIndex <= 3:
                raise HTTPException(400, "correctIndex phải từ 0 đến 3")
            cur.execute("UPDATE dbo.Questions SET CorrectIndex = ? WHERE QuestionId = ?", body.correctIndex, question_id)
        if body.hint is not None:
            cur.execute("UPDATE dbo.Questions SET Hint = ? WHERE QuestionId = ?", body.hint, question_id)
        if body.options is not None:
            if len(body.options) != 4:
                raise HTTPException(400, "Phải có đúng 4 đáp án")
            for i, t in enumerate(body.options):
                cur.execute(
                    "UPDATE dbo.[Options] SET Text = ? WHERE QuestionId = ? AND OptionIndex = ?",
                    t, question_id, i,
                )
        conn.commit()
        return {"ok": True, "questionId": question_id}
    except HTTPException:
        conn.rollback()
        raise
    finally:
        conn.close()


@app.get("/admin/exams")
def admin_list_exams():
    conn = get_conn()
    try:
        cur = conn.cursor()
        cur.execute(
            """
            SELECT e.ExamId, e.Title, e.IsPublished,
                   (SELECT COUNT(*) FROM dbo.Questions q WHERE q.ExamId = e.ExamId)
            FROM dbo.Exams e ORDER BY e.ExamId
            """
        )
        return [
            {"id": r[0], "title": r[1], "published": bool(r[2]), "questionCount": r[3]}
            for r in cur.fetchall()
        ]
    finally:
        conn.close()


@app.get("/admin/exams/{exam_id}")
def admin_get_exam(exam_id: int):
    conn = get_conn()
    try:
        cur = conn.cursor()
        cur.execute("SELECT Title, DurationMinutes, IsPublished FROM dbo.Exams WHERE ExamId = ?", exam_id)
        row = cur.fetchone()
        if row is None:
            raise HTTPException(404, "Không có đề này")
        return {
            "id": exam_id,
            "title": row[0],
            "durationMinutes": row[1],
            "published": bool(row[2]),
            "questions": _fetch_questions(cur, exam_id, with_answers=True),
        }
    finally:
        conn.close()


@app.post("/admin/exams/{exam_id}/publish")
def publish(exam_id: int):
    conn = get_conn()
    try:
        cur = conn.cursor()
        cur.execute("SELECT COUNT(*) FROM dbo.Questions WHERE ExamId = ?", exam_id)
        if cur.fetchone()[0] != 100:
            raise HTTPException(400, "Đề phải có đủ 100 câu trước khi xuất bản")
        cur.execute("UPDATE dbo.Exams SET IsPublished = 1 WHERE ExamId = ?", exam_id)
        conn.commit()
        return {"ok": True, "examId": exam_id, "publishedAt": datetime.now().isoformat()}
    finally:
        conn.close()


@app.get("/admin/exams/{exam_id}/stats")
def stats(exam_id: int):
    conn = get_conn()
    try:
        cur = conn.cursor()
        cur.execute(
            "SELECT COUNT(*), AVG(CAST(Score AS FLOAT)) FROM dbo.Attempts WHERE ExamId = ? AND SubmittedAt IS NOT NULL",
            exam_id,
        )
        attempts, avg_score = cur.fetchone()
        cur.execute(
            """
            SELECT TOP 10 q.QuestionNo,
                   SUM(CASE WHEN a.SelectedIndex IS NOT NULL AND a.SelectedIndex <> q.CorrectIndex THEN 1 ELSE 0 END) AS WrongCount
            FROM dbo.Questions q
            JOIN dbo.Attempts t ON t.ExamId = q.ExamId
            LEFT JOIN dbo.AttemptAnswers a ON a.AttemptId = t.AttemptId AND a.QuestionNo = q.QuestionNo
            WHERE q.ExamId = ?
            GROUP BY q.QuestionNo
            ORDER BY WrongCount DESC, q.QuestionNo
            """,
            exam_id,
        )
        top_wrong = [{"questionNo": r[0], "wrongCount": r[1]} for r in cur.fetchall()]
        return {
            "examId": exam_id,
            "attempts": attempts or 0,
            "averageScore": round(avg_score, 1) if avg_score is not None else None,
            "topWrongQuestions": top_wrong,
        }
    finally:
        conn.close()
