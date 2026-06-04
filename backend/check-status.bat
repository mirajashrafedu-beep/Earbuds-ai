@echo off
REM Check backend server status

echo ========================================
echo Backend Status Check
echo ========================================
echo.

echo Checking Python...
python --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [X] Python is NOT installed or not on PATH
    echo Please install Python 3.8+ and rerun this script.
    exit /b 1
) else (
    echo [OK] Python is available
)

echo.
echo Checking API Health...
set HEALTH_OUTPUT=
for /f "delims=" %%A in ('curl -s http://localhost:8000/api/health 2^>nul') do set HEALTH_OUTPUT=%%A
if "%HEALTH_OUTPUT%"=="" (
    echo [X] API health check failed
    echo Make sure the server is running with START_SERVER.bat
) else (
    echo [OK] API health response: %HEALTH_OUTPUT%
)

echo.
echo ========================================
echo Service URLs:
echo ========================================
echo API:          http://localhost:8000
echo API Docs:     http://localhost:8000/docs
echo Health:       http://localhost:8000/api/health
echo ========================================
echo.

echo To start the server: START_SERVER.bat

echo.
pause
