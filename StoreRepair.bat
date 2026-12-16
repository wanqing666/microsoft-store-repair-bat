@echo off
fltmc >nul 2>&1 || (
    echo ERROR: Run this script as Administrator!
    pause
    exit /b
)

echo ======================
echo Microsoft Store Repair
echo ======================
echo.
echo Note: Script cannot force 5G WiFi. Connect to 5G WiFi manually first.
echo.
pause

echo [1] Reset proxy
netsh winhttp reset proxy
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Internet Settings" /v ProxyEnable /t REG_DWORD /d 0 /f

echo [2] Flush DNS
ipconfig /flushdns

echo [3] Reset Winsock
netsh winsock reset

echo [4] Reset IP stack, log to resetlog.txt
netsh int ip reset resetlog.txt

echo [5] Reset Microsoft Store cache
start /wait wsreset.exe

echo [6] Kill Store process
taskkill /f /im WinStore.App.exe 2>nul
timeout /t 2 /nobreak >nul

echo [7] Re-register Microsoft Store
PowerShell -ExecutionPolicy Bypass -Command "Get-AppxPackage *Microsoft.WindowsStore* -AllUsers | ForEach-Object { if($_.InstallLocation){Add-AppxPackage -DisableDevelopmentMode -Register \"$($_.InstallLocation)\AppXManifest.xml\"} }"

echo.
echo Finished.
echo Restart your PC and test Microsoft Store.
pause
