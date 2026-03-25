# pCloud 同步服務啟動腳本
# 在背景執行監控和同步

$ErrorActionPreference = "Continue"

$ScriptDir = $PSScriptRoot
if (-not $ScriptDir) {
    $ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
}

$ConfigFile = Join-Path $ScriptDir "config.ps1"
$WatcherScript = Join-Path $ScriptDir "watcher.ps1"
$SyncScript = Join-Path $ScriptDir "sync.ps1"

# 確保日誌目錄存在
$LogDir = Join-Path $ScriptDir "logs"
if (-not (Test-Path $LogDir)) {
    New-Item -ItemType Directory -Path $LogDir -Force | Out-Null
}

$LogFile = Join-Path $LogDir "service.log"

function Write-Log {
    param([string]$Message)
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $logEntry = "[$timestamp] $Message"
    Add-Content -Path $LogFile -Value $logEntry
    Write-Host $logEntry
}

Write-Log "========== pCloud Sync Service 啟動 =========="

# 初始同步
Write-Log "執行初始同步..."
& $SyncScript

# 啟動監控
Write-Log "啟動檔案監控..."
Start-Process powershell -ArgumentList "-ExecutionPolicy", "Bypass", "-File", "`"$WatcherScript`"" -WindowStyle Hidden -PassThru

Write-Log "服務已啟動 (背景執行中)"
Write-Log "查看日誌: $LogFile"

# 顯示提示
Write-Host ""
Write-Host "pCloud Sync Service 已在背景啟動"
Write-Host "日誌位置: $LogFile"
Write-Host "停止服務: 執行 uninstall.bat 或關閉 powershell 行程"
Write-Host ""