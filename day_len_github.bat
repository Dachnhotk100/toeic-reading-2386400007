@echo off
chcp 65001 >nul
setlocal
cd /d D:\dartne\filelam\flutter_application_1

echo === 1. Copy backend vao du an (bo qua .env, .venv, __pycache__) ===
robocopy "D:\full-stack-fastapi-template-0.12.0\backend" "backend" /E /XF .env /XD .venv __pycache__ .pytest_cache >nul

echo === 2. Dam bao .env khong bao gio duoc dua len GitHub ===
findstr /x /c:".env" .gitignore >nul 2>&1 || echo .env>>.gitignore
findstr /x /c:"backend/.env" .gitignore >nul 2>&1 || echo backend/.env>>.gitignore
findstr /x /c:".venv/" .gitignore >nul 2>&1 || echo .venv/>>.gitignore

echo === 3. Khoi tao git va commit ===
if not exist .git git init
git branch -M main
git add -A
git rm -r --cached --ignore-unmatch backend/.env .env >nul 2>&1

echo.
echo === KIEM TRA: danh sach file .env dang duoc theo doi (phai TRONG) ===
git ls-files | findstr /i "\.env"
echo === Het danh sach ===
echo.
echo Neu o tren co dong nao la .env thi DONG cua so nay ngay (X) va bao Claude.
pause

git commit -m "TOEIC Reading - 2386400007"
git remote remove origin >nul 2>&1
git remote add origin https://github.com/Dachnhotk100/toeic-reading-2386400007.git
echo === 4. Day len GitHub (co the hien cua so dang nhap GitHub) ===
git push -u origin main
echo.
echo Xong. Mo: https://github.com/Dachnhotk100/toeic-reading-2386400007
pause
