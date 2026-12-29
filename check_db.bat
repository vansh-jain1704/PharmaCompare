@echo off
set OUT=C:\PharmaCompare\backend\database\check_db_log.txt
echo === listening 3306/3307/5000/5173 === > "%OUT%"
netstat -ano | findstr "LISTENING" | findstr ":3306 :3307 :5000 :5173" >> "%OUT%" 2>&1
echo === .env DB_PORT line === >> "%OUT%"
findstr /b "DB_PORT DB_HOST DB_NAME DB_USER" C:\PharmaCompare\backend\.env >> "%OUT%" 2>&1
echo === db-health === >> "%OUT%"
curl -s -m 5 http://127.0.0.1:5000/api/db-health >> "%OUT%" 2>&1
echo. >> "%OUT%"
echo === mysql_data error log tail === >> "%OUT%"
for %%f in (C:\PharmaCompare\backend\mysql_data\*.err) do powershell -NoProfile -Command "Get-Content '%%f' -Tail 15" >> "%OUT%" 2>&1
echo === done === >> "%OUT%"
