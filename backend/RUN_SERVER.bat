@echo off
REM Simple server startup script

echo ========================================
echo AI Translation Earbuds - Starting Server
echo ========================================
echo.

REM Check Python
python --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Python not found!
    echo Please install Python 3.11+ from: https://www.python.org/downloads/
    pause
    exit /b 1
)

echo [OK] Python found
python --version
echo.

REM Install dependencies
echo [INFO] Installing dependencies...
pip install fastapi uvicorn openai-whisper torch googletrans==4.0.0rc1 gtts soundfile numpy python-multipart websockets

echo.
echo [INFO] Starting server...
echo.
echo ========================================
echo Server URLs:
echo ========================================
echo API:          http://localhost:8000
echo API Docs:     http://localhost:8000/docs
echo WebSocket:    ws://localhost:8000/api/ws/translate
echo ========================================
echo.
echo Press Ctrl+C to stop
echo.

python -m uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
