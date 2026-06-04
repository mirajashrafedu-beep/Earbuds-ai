@echo off
echo ============================================
echo  TRANSLATION EARBUDS - FRONTEND (WEB)
echo ============================================
echo.
echo Make sure backend is running first:
echo   cd backend
echo   python -m uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
echo.

REM Change to the script folder and run the Flutter web app from there.
cd /d "%~dp0"
echo Starting Flutter web app at http://localhost:5287
echo.
flutter run -d chrome --web-port=5287

pause
