@echo off
REM HerdGuard local launcher for Windows (UNVERIFIED: written on Linux, please report problems).
REM Run once first: see README "Windows setup".
start "HerdGuard API" cmd /k "cd /d %~dp0backend && .venv\Scripts\activate && uvicorn app.main:app --port 8000"
start "HerdGuard UI" cmd /k "cd /d %~dp0frontend && npm run dev"
echo Backend: http://localhost:8000/docs   Frontend: http://localhost:5173
