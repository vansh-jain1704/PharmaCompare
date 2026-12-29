Set oShell = CreateObject("WScript.Shell")
iRet = oShell.Run("cmd /c netstat -ano | findstr ""LISTENING"" | findstr "":3307 """, 0, True)
If iRet <> 0 Then
    oShell.Run """C:\Program Files\MySQL\MySQL Server 8.0\bin\mysqld.exe"" --defaults-file=""C:\PharmaCompare\backend\mysql.ini"" --console", 0, False
End If
