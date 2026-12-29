@echo off
rem Starts PharmaCompare on this laptop:
rem   1. private MySQL (data in backend\mysql_data, port 3307)
rem   2. backend (Flask, port 5000)
rem   3. frontend (Vite, port 5173)
rem The backend takes about 20-30 seconds to load the OCR libraries.
set STATUS=C:\PharmaCompare\backend\database\start_status.txt
echo starting > "%STATUS%"

netstat -ano | findstr "LISTENING" | findstr ":3307 " >nul
if errorlevel 1 (
  start "PharmaCompare MySQL - keep open" /min "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysqld.exe" --no-defaults --datadir=C:/PharmaCompare/backend/mysql_data --port=3307 --mysqlx=OFF --console
  timeout /t 10 /nobreak >nul
)

rem Stop an old backend still running on port 5000 (it would be using the wrong DB port)
for /f "tokens=5" %%p in ('netstat -ano ^| findstr "LISTENING" ^| findstr "127.0.0.1:5000 "') do taskkill /PID %%p /T /F >> "%STATUS%" 2>&1

start "PharmaCompare backend" cmd /k "cd /d C:\PharmaCompare\backend && set DB_PORT=3307&& C:\PharmaCompare\venv\Scripts\python.exe run.py"

netstat -ano | findstr "LISTENING" | findstr ":5173 " >nul
if errorlevel 1 start "PharmaCompare frontend" cmd /k "cd /d C:\PharmaCompare\frontend && npm run dev"

rem Wait for the backend, then record a DB health check
for /l %%i in (1,1,30) do (
  curl -s -m 3 http://127.0.0.1:5000/api/db-health >> "%STATUS%" 2>&1 && goto ready
  timeout /t 3 /nobreak >nul
)
:ready
echo. >> "%STATUS%"
echo checked >> "%STATUS%"
start "" http://localhost:5173
