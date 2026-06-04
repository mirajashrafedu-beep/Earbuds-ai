@echo off
REM AI Translation Earbuds - Start Server (Windows)

echo ========================================
echo AI Translation Earbuds - Starting Server
echo ========================================
echo.

setlocal enabledelayedexpansion

echo [INFO] Checking for Docker...
docker info >nul 2>&1
if %errorlevel% neq 0 (
    echo [WARN] Docker is not available. Falling back to local Python server.
    echo.
    if not exist "simple_server.py" (
        echo [ERROR] simple_server.py not found in the current directory.
        echo Please run this script from the backend folder.
        pause
        exit /b 1
    )
    echo [INFO] Starting local Python server...
    echo.
    python simple_server.py
    pause
    exit /b 0
)

echo [OK] Docker is available
echo.

REM Check if .env file exists
if not exist .env (
    echo [INFO] Creating .env file from example...
    copy .env.example .env
    echo.
    echo [IMPORTANT] Please edit .env file with your API keys:
    echo - OPENAI_API_KEY
    echo - GOOGLE_TRANSLATE_API_KEY
    echo - ELEVENLABS_API_KEY
    echo.
    echo Press any key after updating .env file...
    pause
)

echo [INFO] Starting services with Docker Compose...
echo.

docker-compose up -d

if %errorlevel% neq 0 (
    echo.
    echo [ERROR] Failed to start services!
    echo Check the error messages above.
    pause
    exit /b 1
)

echo.
echo ========================================
echo [SUCCESS] Server is starting!
echo ========================================
echo.
echo Waiting for services to be ready...
timeout /t 10 /nobreak >nul

echo.
echo Services Status:
docker-compose ps

echo.
echo ========================================
echo Server URLs:
echo ========================================
echo API:              http://localhost:8000
echo API Docs:         http://localhost:8000/docs
echo Health Check:     http://localhost:8000/api/health
echo.
echo Database:         localhost:5432
echo Redis:            localhost:6379
echo ========================================
echo.
echo To view logs:     docker-compose logs -f
echo To stop server:   docker-compose down
echo.
echo Press any key to view logs...
pause

docker-compose logs -f
