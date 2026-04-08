@echo off
REM ============================================================
REM  Authentic Vintage Warehouse - launcher (Windows)
REM ============================================================
REM  Opens two terminal windows:
REM    1. FastAPI backend on http://127.0.0.1:8080
REM    2. Next.js frontend on http://127.0.0.1:3000
REM
REM  Then open http://localhost:3000 in your browser.
REM ============================================================

setlocal
cd /d "%~dp0"

if not exist ".venv\Scripts\activate.bat" (
    echo [ERROR] .venv not found. Run install.bat first.
    exit /b 1
)

if not exist "frontend\.next" (
    echo [ERROR] frontend\.next not found. Run install.bat first.
    exit /b 1
)

REM --- Backend ---------------------------------------------------
REM  DB and uploads live next to the backend folder so they survive
REM  restarts and are easy to back up.
set "DB_DIR=%~dp0backend\data"
if not exist "%DB_DIR%" mkdir "%DB_DIR%"

start "AVW Backend" cmd /k ^
  "cd /d ""%~dp0backend"" ^&^& call ""%~dp0.venv\Scripts\activate.bat"" ^&^& set DB_DIR=%DB_DIR% ^&^& python -m uvicorn app.main:app --host 127.0.0.1 --port 8080 --timeout-keep-alive 75 --timeout-graceful-shutdown 30 --limit-concurrency 100"

REM --- Frontend --------------------------------------------------
start "AVW Frontend" cmd /k ^
  "cd /d ""%~dp0frontend"" ^&^& set BACKEND_URL=http://127.0.0.1:8080 ^&^& npm run start"

echo.
echo Both services are starting in separate windows.
echo Open http://localhost:3000 once they finish booting.
echo Close those windows to stop the app.
endlocal
