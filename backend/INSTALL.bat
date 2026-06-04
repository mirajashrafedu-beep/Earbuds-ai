@echo off
echo ============================================
echo  INSTALLING AI TRANSLATION API
echo ============================================
echo.

echo [1/3] Checking Python...
python --version
if errorlevel 1 (
    echo ERROR: Python not found!
    echo Please install Python from https://www.python.org/
    pause
    exit /b 1
)
echo.

echo [2/3] Installing minimal dependencies...
echo This will install: FastAPI, Uvicorn, and basic tools
echo.
python -m pip install --upgrade pip
python -m pip install -r requirements-minimal.txt
echo.

echo [3/3] Installation complete!
echo.
echo ============================================
echo  READY TO START SERVER
echo ============================================
echo.
echo Run: START_SERVER.bat

echo To install full AI dependencies later, run:

echo   python -m pip install -r requirements.txt

echo.
pause
