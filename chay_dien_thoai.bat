@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion
set IP=
for /f "tokens=2 delims=:" %%a in ('ipconfig ^| findstr /c:"IPv4"') do (
  if not defined IP set IP=%%a
)
set IP=%IP: =%
echo IP may tinh: %IP%
echo.
echo === 1/2 Mo may chu (cho phep dien thoai ket noi) ===
start "Backend" cmd /k "cd /d D:\full-stack-fastapi-template-0.12.0\backend && uv run fastapi dev app/main.py --host 0.0.0.0"
timeout /t 8 >nul
echo === 2/2 Mo app sinh vien cho dien thoai ===
start "Flutter" cmd /k "cd /d D:\dartne\filelam\flutter_application_1 && flutter run -d web-server --web-hostname 0.0.0.0 --web-port 5000 -t lib/kiemtra/main.dart --dart-define=API_BASE=http://%IP%:8000/api/v1"
echo.
echo ================================================
echo Dien thoai va may tinh phai cung WiFi.
echo Khi Flutter bao "is being served at", mo tren dien thoai:
echo     http://%IP%:5000
echo Neu Windows hoi Firewall, bam "Allow access".
echo ================================================
pause
