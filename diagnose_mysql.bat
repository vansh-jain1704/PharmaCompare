@echo off
set OUT=C:\PharmaCompare\backend\database\diagnose_log.txt
echo === netstat 3306/3307 === > "%OUT%"
netstat -ano | findstr ":3306 :3307" >> "%OUT%" 2>&1
echo === mysqld processes === >> "%OUT%"
wmic process where "name='mysqld.exe'" get ProcessId,CommandLine /format:list >> "%OUT%" 2>&1
echo === services === >> "%OUT%"
sc query type= service state= all | findstr /i "mysql" >> "%OUT%" 2>&1
sc qc MySQL80 >> "%OUT%" 2>&1
sc query MySQL80 >> "%OUT%" 2>&1
echo === ProgramData my.ini === >> "%OUT%"
type "C:\ProgramData\MySQL\MySQL Server 8.0\my.ini" | findstr /i "port datadir" >> "%OUT%" 2>&1
echo === done === >> "%OUT%"
