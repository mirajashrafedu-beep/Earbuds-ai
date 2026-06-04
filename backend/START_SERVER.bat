@echo off
echo ============================================
echo  AI TRANSLATION API SERVER
echo ============================================
echo.

echo Starting server...
echo.
echo Server will be available at:
echo   - API:   http://localhost:8000
echo   - Docs:  http://localhost:8000/docs
echo.
echo Press Ctrl+C to stop the server
echo.
echo ============================================
echo.

cd /d "%~dp0"
python -m uvicorn app.main:app --reload --host 0.0.0.0 --port 8000

pause
