@echo off
REM GO LIVE - Start the server now!

echo.
echo ========================================
echo   AI TRANSLATION EARBUDS - GO LIVE
echo ========================================
echo.

REM Check if Docker is available
docker --version >nul 2>&1
if %errorlevel% equ 0 (
    echo [INFO] Docker detected! Starting with Docker...
    echo.
    cd backend
    call start-server.bat
    exit /b 0
)

REM Check if Python is available
python --version >nul 2>&1
if %errorlevel% equ 0 (
    echo [INFO] Python detected! Starting locally...
    echo.
    cd backend
    call start-local.bat
    exit /b 0
)

REM Neither Docker nor Python found
echo [ERROR] Neither Docker nor Python detected!
echo.
echo Please install one of the following:
echo.
echo Option 1: Docker Desktop (Recommended)
echo   Download: https://www.docker.com/products/docker-desktop/
echo.
echo Option 2: Python 3.11+
echo   Download: https://www.python.org/downloads/
echo.
echo After installation, run this script again.
echo.
pause
