@echo off
rem Right-click this file and choose "Run as administrator" to register
rem PharmaCompare MySQL as a Windows Service that starts automatically on boot.
net session >nul 2>&1
if errorlevel 1 (
    echo Error: Please right-click and "Run as administrator".
    pause
    exit /b 1
)

"C:\Program Files\MySQL\MySQL Server 8.0\bin\mysqld.exe" --install PharmaCompare_MySQL --defaults-file="C:\PharmaCompare\backend\mysql.ini"
if errorlevel 1 (
    echo Service installation returned error or service already exists.
) else (
    echo Service 'PharmaCompare_MySQL' installed successfully.
    sc config PharmaCompare_MySQL start= auto
    net start PharmaCompare_MySQL
)
pause
