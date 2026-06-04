@echo off
REM Start server locally without Docker

echo ========================================
echo AI Translation Earbuds - Local Start
echo ========================================
echo.

REM Check Python
python --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Python is not installed!
    echo Please install Python 3.11+ from: https://www.python.org/downloads/
    pause
    exit /b 1
)

echo [OK] Python is installed
python --version

echo.
echo [INFO] Installing dependencies...
pip install fastapi uvicorn sqlalchemy python-jose passlib python-multipart pydantic-settings

echo.
echo [INFO] Creating SQLite database...
if not exist .env (
    echo DATABASE_URL=sqlite:///./translation.db > .env
    echo SECRET_KEY=dev-secret-key-change-in-production >> .env
    echo DEBUG=True >> .env
    echo ENVIRONMENT=development >> .env
)

echo.
echo [INFO] Starting server...
echo.
echo ========================================
echo Server will start at: http://localhost:8000
echo API Docs: http://localhost:8000/docs
echo ========================================
echo.
echo Press Ctrl+C to stop the server
echo.

python -m uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
