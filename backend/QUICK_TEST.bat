@echo off
echo ========================================
echo Testing if server can start...
echo ========================================
echo.

REM Install minimal dependencies
echo Installing FastAPI and Uvicorn...
pip install fastapi uvicorn --quiet

echo.
echo Starting test server...
echo.
echo If this works, you'll see:
echo   - Server running at http://localhost:8000
echo   - Open that URL in your browser
echo.
echo Press Ctrl+C to stop
echo.

python test_server.py
