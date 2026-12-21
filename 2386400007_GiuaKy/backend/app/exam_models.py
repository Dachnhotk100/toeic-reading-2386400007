"""Models cho đề thi TOEIC Reading.

Ánh xạ vào các bảng đã tạo trong ToeicDB (xem schema.sql). Các bảng này
KHÔNG được tạo lại bằng migration của template.
"""

from datetime import datetime

from sqlalchemy import Unicode, UnicodeText
from sqlmodel import Field, SQLModel


class Exam(SQLModel, table=True):
    __tablename__ = "Exams"

    ExamId: int | None = Field(default=None, primary_key=True)
    Title: str = Field(sa_type=Unicode(200))
    DurationMinutes: int = 75
    IsPublished: bool = False
    CreatedAt: datetime | None = None


class Passage(SQLModel, table=True):
    __tablename__ = "Passages"

    PassageId: int | None = Field(default=None, primary_key=True)
    ExamId: int = Field(foreign_key="Exams.ExamId")
    Body: str = Field(sa_type=UnicodeText)


class Question(SQLModel, table=True):
    __tablename__ = "Questions"

    QuestionId: int | None = Field(default=None, primary_key=True)
    ExamId: int = Field(foreign_key="Exams.ExamId")
    PassageId: int | None = Field(default=None, foreign_key="Passages.PassageId")
    QuestionNo: int
    QuestionText: str | None = Field(default=None, sa_type=UnicodeText)
    CorrectIndex: int
    Hint: str | None = Field(default=None, sa_type=UnicodeText)
    Part: int
    AllowPermuteQ: bool = False
    AllowPermuteA: bool = False


class Option(SQLModel, table=True):
    __tablename__ = "Options"

    OptionId: int | None = Field(default=None, primary_key=True)
    QuestionId: int = Field(foreign_key="Questions.QuestionId")
    OptionIndex: int
    Text: str = Field(sa_type=UnicodeText)


class Attempt(SQLModel, table=True):
    __tablename__ = "Attempts"

    AttemptId: int | None = Field(default=None, primary_key=True)
    ExamId: int = Field(foreign_key="Exams.ExamId")
    StudentId: str = Field(sa_type=Unicode(50))
    StartedAt: datetime | None = None
    SubmittedAt: datetime | None = None
    Score: int | None = None


class AttemptAnswer(SQLModel, table=True):
    __tablename__ = "AttemptAnswers"

    AttemptId: int = Field(foreign_key="Attempts.AttemptId", primary_key=True)
    QuestionNo: int = Field(primary_key=True)
    SelectedIndex: int | None = None


class ExamDraft(SQLModel, table=True):
    __tablename__ = "ExamDrafts"

    ExamId: int = Field(foreign_key="Exams.ExamId", primary_key=True)
    StudentId: str = Field(sa_type=Unicode(50), primary_key=True)
    AnswersJson: str = Field(default="{}", sa_type=UnicodeText)
    UpdatedAt: datetime | None = None
