@echo off
chcp 65001 >nul
echo === 1/2 Mo may chu (backend) ===
start "Backend" cmd /k "cd /d D:\full-stack-fastapi-template-0.12.0\backend && uv run fastapi dev app/main.py"
timeout /t 8 >nul
start "" http://localhost:8000/teacher
echo === 2/2 Mo app sinh vien (Flutter web) ===
start "Flutter" cmd /k "cd /d D:\dartne\filelam\flutter_application_1 && flutter run -d chrome -t lib/kiemtra/main.dart"
echo Giao vien: http://localhost:8000/teacher
echo Tai lieu API: http://localhost:8000/docs
pause
