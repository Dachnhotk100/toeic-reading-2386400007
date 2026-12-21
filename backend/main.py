"""FastAPI backend serving student records from SQL Server or built-in sample data."""

from contextlib import contextmanager
from datetime import date, datetime
from decimal import Decimal
import os
from pathlib import Path
from typing import Iterator

from dotenv import load_dotenv
from fastapi import FastAPI, HTTPException, Query
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles
import pyodbc
from pydantic import BaseModel

BASE_DIR = Path(__file__).resolve().parent
ENV_PATH = BASE_DIR / ".env"
WEB_BUILD_DIR = BASE_DIR.parent / "build" / "web"
load_dotenv(ENV_PATH)


class Student(BaseModel):
    """Thông tin một sinh viên trả về từ API."""

    ma_sv: str
    ho_ten: str
    ngay_sinh: str
    gioi_tinh: str
    lop: str
    nganh: str
    email: str
    so_dien_thoai: str
    gpa: float


SAMPLE_STUDENTS: list[Student] = [
    Student(
        ma_sv="2386400007",
        ho_ten="Phạm Nguyễn Quốc Bình",
        ngay_sinh="2005-03-15",
        gioi_tinh="Nam",
        lop="23DTH1A",
        nganh="Công nghệ thông tin",
        email="binh.pnq@sv.edu.vn",
        so_dien_thoai="0901234567",
        gpa=3.65,
    ),
    Student(
        ma_sv="2386400012",
        ho_ten="Nguyễn Thị Minh Anh",
        ngay_sinh="2005-07-22",
        gioi_tinh="Nữ",
        lop="23DTH1A",
        nganh="Công nghệ thông tin",
        email="anh.ntm@sv.edu.vn",
        so_dien_thoai="0902345678",
        gpa=3.82,
    ),
    Student(
        ma_sv="2386400025",
        ho_ten="Trần Hoàng Nam",
        ngay_sinh="2005-01-10",
        gioi_tinh="Nam",
        lop="23DTH1B",
        nganh="Kỹ thuật phần mềm",
        email="nam.th@sv.edu.vn",
        so_dien_thoai="0903456789",
        gpa=3.40,
    ),
    Student(
        ma_sv="2386400038",
        ho_ten="Lê Thu Hương",
        ngay_sinh="2005-11-05",
        gioi_tinh="Nữ",
        lop="23DTH1B",
        nganh="Hệ thống thông tin",
        email="huong.lt@sv.edu.vn",
        so_dien_thoai="0904567890",
        gpa=3.90,
    ),
    Student(
        ma_sv="2386400049",
        ho_ten="Võ Đức Mạnh",
        ngay_sinh="2005-05-19",
        gioi_tinh="Nam",
        lop="23DTH1C",
        nganh="Khoa học dữ liệu",
        email="manh.vd@sv.edu.vn",
        so_dien_thoai="0905678901",
        gpa=3.25,
    ),
    Student(
        ma_sv="2386400061",
        ho_ten="Đặng Ngọc Bảo Trân",
        ngay_sinh="2005-09-28",
        gioi_tinh="Nữ",
        lop="23DTH1C",
        nganh="Trí tuệ nhân tạo",
        email="tran.dnb@sv.edu.vn",
        so_dien_thoai="0906789012",
        gpa=3.74,
    ),
]


def get_data_source() -> str:
    """Trả về chế độ nguồn dữ liệu: 'mock' hoặc 'sqlserver'."""
    return os.getenv("DATA_SOURCE", "sqlserver").strip().lower()


def build_connection_string() -> str:
    """Tạo chuỗi kết nối ODBC cho Microsoft SQL Server từ biến môi trường."""
    driver = os.getenv("DB_DRIVER", "ODBC Driver 18 for SQL Server")
    server = os.getenv("DB_SERVER", r".\SERVER")
    database = os.getenv("DB_NAME", "QuanLySinhVien")
    trusted = os.getenv("DB_TRUSTED_CONNECTION", "no").strip().lower() in {
        "1",
        "true",
        "yes",
    }
    trust_cert = os.getenv("DB_TRUST_CERT", "yes").strip().lower() in {
        "1",
        "true",
        "yes",
    }

    parts = [
        f"DRIVER={{{driver}}}",
        f"SERVER={server}",
        f"DATABASE={database}",
    ]
    if trusted:
        parts.append("Trusted_Connection=yes")
    else:
        username = os.getenv("DB_USERNAME", "sa")
        password = os.getenv("DB_PASSWORD", "")
        parts.append(f"UID={username}")
        parts.append(f"PWD={password}")

    if trust_cert:
        parts.append("TrustServerCertificate=yes")

    return ";".join(parts) + ";"


@contextmanager
def get_db_connection() -> Iterator[pyodbc.Connection]:
    """Mở và đóng kết nối SQL Server an toàn."""
    conn_str = build_connection_string()
    conn = pyodbc.connect(conn_str, timeout=5)
    try:
        yield conn
    finally:
        conn.close()


def _row_to_student(row: tuple) -> Student:
    """Chuyển một dòng dữ liệu SQL Server thành đối tượng Student."""
    ngay_sinh_val = row[2]
    if isinstance(ngay_sinh_val, (date, datetime)):
        ngay_sinh_str = ngay_sinh_val.strftime("%Y-%m-%d")
    else:
        ngay_sinh_str = str(ngay_sinh_val)

    gpa_val = row[8]
    gpa_float = float(gpa_val) if isinstance(gpa_val, Decimal) else float(gpa_val)

    return Student(
        ma_sv=str(row[0]).strip(),
        ho_ten=str(row[1]).strip(),
        ngay_sinh=ngay_sinh_str,
        gioi_tinh=str(row[3]).strip(),
        lop=str(row[4]).strip(),
        nganh=str(row[5]).strip(),
        email=str(row[6]).strip(),
        so_dien_thoai=str(row[7]).strip(),
        gpa=round(gpa_float, 2),
    )


def _filter_sample_students(q: str | None) -> list[Student]:
    """Lọc danh sách sinh viên tự tạo theo từ khóa."""
    if not q or not q.strip():
        return SAMPLE_STUDENTS
    keyword = q.strip().lower()
    return [
        sv
        for sv in SAMPLE_STUDENTS
        if keyword in sv.ma_sv.lower()
        or keyword in sv.ho_ten.lower()
        or keyword in sv.lop.lower()
        or keyword in sv.nganh.lower()
    ]


app = FastAPI(
    title="Student Management API",
    description="API lấy danh sách sinh viên từ Microsoft SQL Server hoặc dữ liệu mẫu.",
    version="1.0.0",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["GET"],
    allow_headers=["*"],
)


@app.get("/api/health")
def health_check() -> dict[str, str]:
    """Kiểm tra trạng thái API."""
    return {
        "status": "ok",
        "message": "Student API is running",
        "data_source": get_data_source(),
    }


@app.get("/api/students", response_model=list[Student])
def get_students(
    q: str | None = Query(default=None, description="Tìm theo mã SV, họ tên, lớp hoặc ngành"),
) -> list[Student]:
    """Truy vấn danh sách sinh viên từ SQL Server hoặc dữ liệu mẫu."""
    if get_data_source() == "mock":
        return _filter_sample_students(q)

    base_sql = (
        "SELECT MaSV, HoTen, NgaySinh, GioiTinh, Lop, Nganh, Email, SoDienThoai, GPA "
        "FROM dbo.SinhVien"
    )
    params: list[str] = []
    if q and q.strip():
        keyword = f"%{q.strip()}%"
        base_sql += (
            " WHERE MaSV LIKE ? OR HoTen LIKE ? OR Lop LIKE ? OR Nganh LIKE ?"
        )
        params.extend([keyword, keyword, keyword, keyword])
    base_sql += " ORDER BY MaSV ASC"

    try:
        with get_db_connection() as conn:
            cursor = conn.cursor()
            cursor.execute(base_sql, params)
            rows = cursor.fetchall()
            return [_row_to_student(row) for row in rows]
    except pyodbc.Error as exc:
        raise HTTPException(
            status_code=500,
            detail=f"Không thể truy vấn SQL Server: {exc}",
        ) from exc


@app.get("/api/students/{ma_sv}", response_model=Student)
def get_student_by_id(ma_sv: str) -> Student:
    """Lấy thông tin chi tiết một sinh viên theo mã sinh viên."""
    if get_data_source() == "mock":
        for sv in SAMPLE_STUDENTS:
            if sv.ma_sv == ma_sv:
                return sv
        raise HTTPException(status_code=404, detail=f"Không tìm thấy sinh viên {ma_sv}")

    sql = (
        "SELECT MaSV, HoTen, NgaySinh, GioiTinh, Lop, Nganh, Email, SoDienThoai, GPA "
        "FROM dbo.SinhVien WHERE MaSV = ?"
    )
    try:
        with get_db_connection() as conn:
            cursor = conn.cursor()
            cursor.execute(sql, [ma_sv])
            row = cursor.fetchone()
    except pyodbc.Error as exc:
        raise HTTPException(
            status_code=500,
            detail=f"Không thể truy vấn SQL Server: {exc}",
        ) from exc

    if row is None:
        raise HTTPException(status_code=404, detail=f"Không tìm thấy sinh viên {ma_sv}")
    return _row_to_student(row)


if WEB_BUILD_DIR.is_dir():
    app.mount(
        "/",
        StaticFiles(directory=str(WEB_BUILD_DIR), html=True),
        name="flutter_web",
    )


if __name__ == "__main__":
    import uvicorn

    uvicorn.run("main:app", host="0.0.0.0", port=8000, reload=True)
