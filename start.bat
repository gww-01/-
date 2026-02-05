@echo off
echo Starting Medical Resources Platform...
echo.

echo Starting Backend Server...
cd /d "%~dp0backend"
start "Backend Server" python -m uvicorn app.main:app --reload --host 0.0.0.0 --port 8000

timeout /t 3 /nobreak >nul

echo Starting Frontend Server...
cd /d "%~dp0frontend"
start "Frontend Server" npm run dev

echo.
echo Servers started!
echo Backend: http://localhost:8000
echo Frontend: http://localhost:3000
echo.
echo Press any key to stop servers...
pause >nul

taskkill /FI "WINDOWTITLE eq Backend Server*" /F >nul 2>&1
taskkill /FI "WINDOWTITLE eq Frontend Server*" /F >nul 2>&1

echo Servers stopped.
