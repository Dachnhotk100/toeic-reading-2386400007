@echo off
cd /d "%~dp0"
".venv\Scripts\uvicorn.exe" main:app --host 0.0.0.0 --port 8000 --reload
pause
