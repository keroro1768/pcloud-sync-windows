@echo off
REM pCloud Sync Windows 移除腳本
REM 需要管理員權限執行

echo ============================================
echo   pCloud Sync Windows 移除程式
echo ============================================
echo.

REM 檢查是否管理員
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo [錯誤] 請以管理員身份執行此腳本
    pause
    exit /b 1
)

echo [1/2] 移除排程任務...
schtasks /delete /tn "pCloudSyncWindows" /f

echo [OK] 排程任務已移除

echo.
echo [2/2] 移除啟動捷徑...
del /f /q "%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup\pCloudSyncWindows.lnk"

echo [OK] 啟動捷徑已移除

echo.
echo ============================================
echo   移除完成！
echo ============================================

pause