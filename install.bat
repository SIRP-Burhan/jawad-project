@echo off
REM ============================================================
REM  Authentic Vintage Warehouse - one-time setup (Windows)
REM ============================================================
REM  Requires:
REM    - Python 3.12 (https://www.python.org/downloads/windows/)
REM    - Node.js 20 LTS (https://nodejs.org/en/download)
REM    - ffmpeg in PATH (https://www.gyan.dev/ffmpeg/builds/)
REM ============================================================

setlocal
cd /d "%~dp0"

echo.
echo === Checking prerequisites ===
where python >nul 2>&1 || ( echo [ERROR] python not found in PATH & exit /b 1 )
where node   >nul 2>&1 || ( echo [ERROR] node not found in PATH   & exit /b 1 )
where npm    >nul 2>&1 || ( echo [ERROR] npm not found in PATH    & exit /b 1 )
where ffmpeg >nul 2>&1 || ( echo [WARN]  ffmpeg not found in PATH - video transcoding will fail )

echo.
echo === Creating Python virtual environment ===
if not exist ".venv" (
    python -m venv .venv || exit /b 1
)

echo.
echo === Installing Python dependencies ===
call .venv\Scripts\activate.bat
python -m pip install --upgrade pip || exit /b 1
pip install -r backend\requirements.txt || exit /b 1

echo.
echo === Installing frontend dependencies ===
pushd frontend
call npm ci || ( popd & exit /b 1 )

echo.
echo === Building the Next.js frontend ===
call npm run build || ( popd & exit /b 1 )
popd

echo.
echo === Setup complete ===
echo Run start.bat to launch the app.
endlocal
