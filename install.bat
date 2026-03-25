@echo off
REM pCloud Sync Windows 安裝腳本
REM 需要管理員權限執行

echo ============================================
echo   pCloud Sync Windows 安裝程式
echo ============================================
echo.

REM 檢查是否管理員
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo [錯誤] 請以管理員身份執行此腳本
    echo 請在 PowerShell 中執行：Run as Administrator
    pause
    exit /b 1
)

REM 取得腳本所在目錄
set "SCRIPT_DIR=%~dp0"
set "SCRIPT_DIR=%SCRIPT_DIR:~0,-1%"

echo [1/2] 建立開機排程任務...
schtasks /create /tn "pCloudSyncWindows" /tr "powershell -ExecutionPolicy Bypass -File \"%SCRIPT_DIR%\start.ps1\"" /sc onstart /rl limited /f

if %errorLevel% equ 0 (
    echo [OK] 排程任務已建立
) else (
    echo [錯誤] 排程任務建立失敗
    pause
    exit /b 1
)

echo [2/2] 建立 Windows 啟動捷徑...
powershell -Command "$WshShell = New-Object -ComObject WScript.Shell; $Shortcut = $WshShell.CreateShortcut('%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup\pCloudSyncWindows.lnk'); $Shortcut.TargetPath = 'powershell.exe'; $Shortcut.Arguments = '-ExecutionPolicy Bypass -File \"%SCRIPT_DIR%\start.ps1\"'; $Shortcut.WorkingDirectory = '%SCRIPT_DIR%'; $Shortcut.Save()"

echo [OK] 啟動捷徑已建立

echo.
echo ============================================
echo   安裝完成！
echo   pCloud Sync Service 將在開機時自動啟動
echo ============================================
echo.
echo 如果要立即啟動，請執行：
echo   powershell -ExecutionPolicy Bypass -File "%SCRIPT_DIR%\start.ps1"
echo.
echo 如果要移除，請執行：
echo   uninstall.bat
echo.

pause