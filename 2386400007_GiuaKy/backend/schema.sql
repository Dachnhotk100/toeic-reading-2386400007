-- ToeicDB schema (SQL Server). Chạy một lần trên database ToeicDB.
USE ToeicDB;
GO

CREATE TABLE dbo.Exams (
    ExamId          INT IDENTITY(1,1) PRIMARY KEY,
    Title           NVARCHAR(200) NOT NULL,
    DurationMinutes INT NOT NULL CONSTRAINT DF_Exams_Duration DEFAULT 75,
    IsPublished     BIT NOT NULL CONSTRAINT DF_Exams_Published DEFAULT 0,
    CreatedAt       DATETIME2 NOT NULL CONSTRAINT DF_Exams_Created DEFAULT SYSDATETIME()
);

CREATE TABLE dbo.Passages (
    PassageId INT IDENTITY(1,1) PRIMARY KEY,
    ExamId    INT NOT NULL REFERENCES dbo.Exams(ExamId) ON DELETE CASCADE,
    Body      NVARCHAR(MAX) NOT NULL
);

CREATE TABLE dbo.Questions (
    QuestionId   INT IDENTITY(1,1) PRIMARY KEY,
    ExamId       INT NOT NULL REFERENCES dbo.Exams(ExamId) ON DELETE CASCADE,
    PassageId    INT NULL REFERENCES dbo.Passages(PassageId),
    QuestionNo   INT NOT NULL,
    QuestionText NVARCHAR(MAX) NULL,
    CorrectIndex TINYINT NOT NULL CONSTRAINT CK_Questions_Correct CHECK (CorrectIndex BETWEEN 0 AND 3),
    Hint         NVARCHAR(MAX) NULL,
    Part         TINYINT NOT NULL CONSTRAINT CK_Questions_Part CHECK (Part IN (5, 6, 7)),
    AllowPermuteQ BIT NOT NULL CONSTRAINT DF_Questions_PermQ DEFAULT 0,
    AllowPermuteA BIT NOT NULL CONSTRAINT DF_Questions_PermA DEFAULT 0,
    CONSTRAINT UQ_Questions_ExamNo UNIQUE (ExamId, QuestionNo)
);

CREATE TABLE dbo.[Options] (
    OptionId    INT IDENTITY(1,1) PRIMARY KEY,
    QuestionId  INT NOT NULL REFERENCES dbo.Questions(QuestionId) ON DELETE CASCADE,
    OptionIndex TINYINT NOT NULL CONSTRAINT CK_Options_Index CHECK (OptionIndex BETWEEN 0 AND 3),
    Text        NVARCHAR(MAX) NOT NULL,
    CONSTRAINT UQ_Options_QuestionIndex UNIQUE (QuestionId, OptionIndex)
);

CREATE TABLE dbo.Attempts (
    AttemptId   INT IDENTITY(1,1) PRIMARY KEY,
    ExamId      INT NOT NULL REFERENCES dbo.Exams(ExamId),
    StudentId   NVARCHAR(50) NOT NULL,
    StartedAt   DATETIME2 NOT NULL CONSTRAINT DF_Attempts_Started DEFAULT SYSDATETIME(),
    SubmittedAt DATETIME2 NULL,
    Score       INT NULL
);

CREATE TABLE dbo.AttemptAnswers (
    AttemptId     INT NOT NULL REFERENCES dbo.Attempts(AttemptId) ON DELETE CASCADE,
    QuestionNo    INT NOT NULL,
    SelectedIndex TINYINT NULL CONSTRAINT CK_AttemptAnswers_Sel CHECK (SelectedIndex IS NULL OR SelectedIndex BETWEEN 0 AND 3),
    CONSTRAINT PK_AttemptAnswers PRIMARY KEY (AttemptId, QuestionNo)
);

CREATE TABLE dbo.ExamDrafts (
    ExamId      INT NOT NULL REFERENCES dbo.Exams(ExamId) ON DELETE CASCADE,
    StudentId   NVARCHAR(50) NOT NULL,
    AnswersJson NVARCHAR(MAX) NOT NULL CONSTRAINT DF_ExamDrafts_Answers DEFAULT '{}',
    UpdatedAt   DATETIME2 NOT NULL CONSTRAINT DF_ExamDrafts_Updated DEFAULT SYSDATETIME(),
    CONSTRAINT PK_ExamDrafts PRIMARY KEY (ExamId, StudentId)
);
GO

-- Kiểm tra: số bảng đã tạo (kỳ vọng 7) và số dòng (kỳ vọng 0 ở mỗi bảng)
SELECT COUNT(*) AS SoBang FROM sys.tables WHERE name IN ('Exams','Passages','Questions','Options','Attempts','AttemptAnswers','ExamDrafts');
SELECT 'Exams' AS Bang, COUNT(*) AS SoDong FROM dbo.Exams
UNION ALL SELECT 'Passages', COUNT(*) FROM dbo.Passages
UNION ALL SELECT 'Questions', COUNT(*) FROM dbo.Questions
UNION ALL SELECT 'Options', COUNT(*) FROM dbo.[Options]
UNION ALL SELECT 'Attempts', COUNT(*) FROM dbo.Attempts
UNION ALL SELECT 'AttemptAnswers', COUNT(*) FROM dbo.AttemptAnswers;
