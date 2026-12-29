@echo off
rem Checks if PharmaCompare dedicated MySQL is listening on 3307; starts it if not.
netstat -ano | findstr "LISTENING" | findstr ":3307 " >nul
if errorlevel 1 (
    start "PharmaCompare MySQL - port 3307" /min "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysqld.exe" --defaults-file="C:\PharmaCompare\backend\mysql.ini" --console
)
