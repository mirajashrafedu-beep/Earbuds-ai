@echo off
cls
echo.
echo ╔════════════════════════════════════════════════════════════╗
echo ║                                                            ║
echo ║        AI TRANSLATION EARBUDS API - QUICK START            ║
echo ║                                                            ║
echo ╚════════════════════════════════════════════════════════════╝
echo.
echo.
echo What would you like to do?
echo.
echo   1. Check System Status
echo   2. Install Dependencies
echo   3. Start Server
echo   4. View Documentation
echo   5. Exit
echo.
set /p choice="Enter your choice (1-5): "

if "%choice%"=="1" goto check
if "%choice%"=="2" goto install
if "%choice%"=="3" goto start
if "%choice%"=="4" goto docs
if "%choice%"=="5" goto end

:check
echo.
echo Checking system status...
cd backend
call CHECK_STATUS.bat
goto menu

:install
echo.
echo Installing dependencies...
cd backend
call INSTALL.bat
goto menu

:start
echo.
echo Starting server...
cd backend
call START_SERVER.bat
goto menu

:docs
echo.
echo Opening documentation...
start QUICK_START_GUIDE.md
goto menu

:menu
echo.
echo Press any key to return to menu...
pause >nul
cls
goto :eof

:end
echo.
echo Goodbye!
timeout /t 2 >nul
exit
