@echo off
cd /d C:\PharmaCompare
set LOG=C:\PharmaCompare\backend\database\update_log.txt
echo === before === > "%LOG%"
git branch --show-current >> "%LOG%" 2>&1
git log --oneline -1 >> "%LOG%" 2>&1
git status --short >> "%LOG%" 2>&1

echo === 1. save copy of local init_db.py change === >> "%LOG%"
git diff -- backend/database/init_db.py > backend\database\init_db_local_fix.patch 2>> "%LOG%"
copy /y backend\database\init_db.py backend\database\init_db_local_fix.py.bak >> "%LOG%" 2>&1

echo === 2. undo local init_db.py change === >> "%LOG%"
git checkout -- backend/database/init_db.py >> "%LOG%" 2>&1

echo === 3. pull latest main === >> "%LOG%"
git pull --ff-only origin main >> "%LOG%" 2>&1
if errorlevel 1 (
  echo PULL FAILED >> "%LOG%"
  goto end
)
rem keep the local main branch in step too
git fetch origin main:main >> "%LOG%" 2>&1

echo === after === >> "%LOG%"
git branch --show-current >> "%LOG%" 2>&1
git log --oneline -2 >> "%LOG%" 2>&1
git status --short >> "%LOG%" 2>&1
echo PULL OK >> "%LOG%"
:end
echo done >> "%LOG%"
