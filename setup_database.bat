@echo off
rem PharmaCompare - database setup using the project's own private MySQL
rem (data in backend\mysql_data, port 3307). No MySQL root password needed.
cd /d C:\PharmaCompare\backend
set BIN=C:\Program Files\MySQL\MySQL Server 8.0\bin
set PY=C:\PharmaCompare\venv\Scripts\python.exe
set LOG=C:\PharmaCompare\backend\database\setup_log.txt
set DB_PORT=3307
echo PharmaCompare database setup (private MySQL on 3307) > "%LOG%"

echo Step 0: starting private MySQL on port 3307...
netstat -ano | findstr "LISTENING" | findstr ":3307 " >nul
if errorlevel 1 (
  start "PharmaCompare MySQL - keep open" /min "%BIN%\mysqld.exe" --no-defaults --datadir=C:/PharmaCompare/backend/mysql_data --port=3307 --mysqlx=OFF --console
  timeout /t 20 /nobreak >nul
)
netstat -ano | findstr "LISTENING" | findstr ":3307 " >> "%LOG%" 2>&1
if errorlevel 1 (
  echo STEP0 FAILED - mysqld did not start on 3307 >> "%LOG%"
  goto fail
)
echo STEP0 OK >> "%LOG%"

echo Step 1/4: database and app user...
"%BIN%\mysql.exe" -h 127.0.0.1 -P 3307 -u root --password= -e "source C:/PharmaCompare/backend/database/setup_local_db.sql" >> "%LOG%" 2>&1
if not errorlevel 1 goto step1ok
echo root without password failed, testing app user >> "%LOG%"
"%BIN%\mysql.exe" -h 127.0.0.1 -P 3307 -u pharmacompare_app --password=pharmacompare_secret -e "USE pharmacompare; SELECT 'app user ok';" >> "%LOG%" 2>&1
if errorlevel 1 (
  echo STEP1 FAILED >> "%LOG%"
  goto fail
)
:step1ok
echo STEP1 OK >> "%LOG%"

echo Step 2/4: creating tables...
"%PY%" database\init_db.py >> "%LOG%" 2>&1 || goto fail
echo STEP2 OK >> "%LOG%"

echo Step 3/4: importing ~254,000 medicines (takes a few minutes)...
"%PY%" database\import_medicines.py >> "%LOG%" 2>&1 || goto fail
echo STEP3 OK >> "%LOG%"

echo Step 4/4: filling derived columns...
"%PY%" database\migrate_derived_columns.py >> "%LOG%" 2>&1 || goto fail
echo STEP4 OK >> "%LOG%"
echo ALL DONE >> "%LOG%"
echo.
echo DONE - database is ready. You can close this window.
pause
exit /b 0

:fail
echo FAILED >> "%LOG%"
echo A step FAILED - see %LOG%
pause
exit /b 1
