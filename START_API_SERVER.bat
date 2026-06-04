@echo off
REM Ultimate startup script for AI Translation API

echo.
echo ========================================
echo   AI TRANSLATION EARBUDS API
echo   Real-Time Speech Translation Backend
echo ========================================
echo.

REM Check Python
python --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [X] Python not installed!
    echo.
    echo Please install Python 3.11+ from:
    echo https://www.python.org/downloads/
    echo.
    echo Make sure to check "Add Python to PATH" during installation!
    pause
    exit /b 1
)

echo [OK] Python installed
python --version
echo.

REM Navigate to backend
cd backend

REM Install dependencies
echo [INFO] Installing dependencies (this may take a few minutes)...
echo.
pip install --quiet fastapi uvicorn openai-whisper torch googletrans==4.0.0rc1 gtts soundfile numpy python-multipart websockets pydantic

if %errorlevel% neq 0 (
    echo.
    echo [WARNING] Some packages failed to install
    echo Trying alternative installation...
    pip install -r requirements.txt
)

echo.
echo [OK] Dependencies installed
echo.

REM Start server
echo ========================================
echo   SERVER STARTING...
echo ========================================
echo.
echo Your API will be available at:
echo.
echo   API:          http://localhost:8000
echo   API Docs:     http://localhost:8000/docs
echo   WebSocket:    ws://localhost:8000/api/ws/translate
echo.
echo ========================================
echo.
echo [INFO] Opening API documentation in browser...
timeout /t 3 /nobreak >nul
start http://localhost:8000/docs

echo.
echo [INFO] Server is starting...
echo.
echo Press Ctrl+C to stop the server
echo.

python -m uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
