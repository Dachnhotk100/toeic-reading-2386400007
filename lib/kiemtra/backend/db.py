import os
import pyodbc

# Mật khẩu đọc từ biến môi trường TOEIC_DB_PASSWORD, không ghi vào code.
SERVER = r".\SERVER"
DATABASE = "ToeicDB"
USER = "sa"
DRIVER = "ODBC Driver 18 for SQL Server"


def _conn_str() -> str:
    pwd = os.environ.get("TOEIC_DB_PASSWORD")
    if not pwd:
        raise RuntimeError("Chưa đặt biến môi trường TOEIC_DB_PASSWORD")
    return (
        f"DRIVER={{{DRIVER}}};SERVER={SERVER};DATABASE={DATABASE};"
        f"UID={USER};PWD={pwd};TrustServerCertificate=yes;"
    )


def get_conn():
    return pyodbc.connect(_conn_str(), autocommit=False)
