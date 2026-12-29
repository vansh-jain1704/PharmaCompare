@echo off
cd /d C:\PharmaCompare\backend
set DB_PORT=3307
set PY=C:\PharmaCompare\venv\Scripts\python.exe
set LOG=C:\PharmaCompare\backend\database\post_update_log.txt
echo === init_db === > "%LOG%"
"%PY%" database\init_db.py >> "%LOG%" 2>&1 || (echo INIT FAILED >> "%LOG%" & goto end)
echo === register_data_sources === >> "%LOG%"
"%PY%" database\register_data_sources.py >> "%LOG%" 2>&1 || echo REGISTER FAILED >> "%LOG%"
echo === restart app === >> "%LOG%"
call C:\PharmaCompare\start-pharmacompare.bat
:end
echo done >> "%LOG%"
