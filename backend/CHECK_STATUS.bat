flutter pub get
flutter run@echo off
echo ============================================
echo  SYSTEM STATUS CHECK
echo ============================================
echo.

echo [1] Checking Python...
python --version
if errorlevel 1 (
    echo ❌ Python NOT installed
) else (
    echo ✅ Python installed
)
echo.

echo [2] Checking FastAPI...
python -c "import fastapi; print('✅ FastAPI version:', fastapi.__version__)" 2>nul
if errorlevel 1 (
    echo ❌ FastAPI NOT installed
    echo    Run: INSTALL.bat
)
echo.

echo [3] Checking Uvicorn...
python -c "import uvicorn; print('✅ Uvicorn installed')" 2>nul
if errorlevel 1 (
    echo ❌ Uvicorn NOT installed
    echo    Run: INSTALL.bat
)
echo.

echo [4] Checking server files...
if exist "simple_server.py" (
    echo ✅ simple_server.py found
) else (
    echo ❌ simple_server.py NOT found
)
echo.

echo ============================================
echo  NEXT STEPS
echo ============================================
echo.
echo If any items show ❌, run: INSTALL.bat
echo If all items show ✅, run: START_SERVER.bat
echo.
pause
