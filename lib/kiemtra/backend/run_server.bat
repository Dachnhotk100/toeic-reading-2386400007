@echo off
REM Chạy backend TOEIC. Trước đó phải đặt biến TOEIC_DB_PASSWORD trên máy.
cd /d %~dp0
if "%TOEIC_DB_PASSWORD%"=="" (
  echo Chua dat bien moi truong TOEIC_DB_PASSWORD
  pause
  exit /b 1
)
python -m uvicorn main:app --reload --port 8000
