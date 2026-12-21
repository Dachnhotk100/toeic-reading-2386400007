"""Unit tests for the student FastAPI backend (mock data and SQL Server modes)."""

from contextlib import contextmanager
from datetime import date
from decimal import Decimal
import os
import unittest
from unittest.mock import MagicMock, patch

from fastapi.testclient import TestClient

import main


class StudentApiTests(unittest.TestCase):
    """Kiểm thử API sinh viên cho cả chế độ mock và sqlserver."""

    def setUp(self) -> None:
        self.client = TestClient(main.app)

    def test_health_check(self) -> None:
        res = self.client.get("/api/health")
        self.assertEqual(res.status_code, 200)
        self.assertEqual(res.json()["status"], "ok")

    def test_get_students_mock_mode_and_search(self) -> None:
        with patch.dict(os.environ, {"DATA_SOURCE": "mock"}):
            res = self.client.get("/api/students")
            self.assertEqual(res.status_code, 200)
            self.assertEqual(len(res.json()), 6)

            filtered = self.client.get("/api/students", params={"q": "23DTH1A"})
            self.assertEqual(filtered.status_code, 200)
            self.assertEqual(len(filtered.json()), 2)

            one = self.client.get("/api/students/2386400007")
            self.assertEqual(one.status_code, 200)
            self.assertEqual(one.json()["ho_ten"], "Phạm Nguyễn Quốc Bình")

            missing = self.client.get("/api/students/NOTEXIST")
            self.assertEqual(missing.status_code, 404)

    def test_get_students_sqlserver_success(self) -> None:
        mock_rows = [
            (
                "2386400007",
                "Phạm Nguyễn Quốc Bình",
                date(2005, 3, 15),
                "Nam",
                "23DTH1A",
                "Công nghệ thông tin",
                "binh.pnq@sv.edu.vn",
                "0901234567",
                Decimal("3.65"),
            )
        ]
        mock_cursor = MagicMock()
        mock_cursor.fetchall.return_value = mock_rows
        mock_conn = MagicMock()
        mock_conn.cursor.return_value = mock_cursor

        @contextmanager
        def fake_conn():
            yield mock_conn

        with patch.dict(os.environ, {"DATA_SOURCE": "sqlserver"}):
            with patch.object(main, "get_db_connection", fake_conn):
                res = self.client.get("/api/students")

        self.assertEqual(res.status_code, 200)
        data = res.json()
        self.assertEqual(len(data), 1)
        self.assertEqual(data[0]["ma_sv"], "2386400007")
        self.assertEqual(data[0]["ho_ten"], "Phạm Nguyễn Quốc Bình")
        self.assertEqual(data[0]["ngay_sinh"], "2005-03-15")
        self.assertEqual(data[0]["gpa"], 3.65)

    def test_get_student_sqlserver_not_found(self) -> None:
        mock_cursor = MagicMock()
        mock_cursor.fetchone.return_value = None
        mock_conn = MagicMock()
        mock_conn.cursor.return_value = mock_cursor

        @contextmanager
        def fake_conn():
            yield mock_conn

        with patch.dict(os.environ, {"DATA_SOURCE": "sqlserver"}):
            with patch.object(main, "get_db_connection", fake_conn):
                res = self.client.get("/api/students/NOTEXIST")

        self.assertEqual(res.status_code, 404)


if __name__ == "__main__":
    unittest.main()
