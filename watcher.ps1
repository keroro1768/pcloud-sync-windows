# pCloud 檔案監控腳本
# 使用 PowerShell FileSystemWatcher 監控檔案變更

param(
    [string]$ConfigPath = ""
)

$ErrorActionPreference = "Continue"

# 載入設定
$ScriptDir = $PSScriptRoot
if (-not $ScriptDir) {
    $ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
}

if ($ConfigPath -and (Test-Path $ConfigPath)) {
    . $ConfigPath
} else {
    $ConfigFile = Join-Path $ScriptDir "config.ps1"
    if (Test-Path $ConfigFile) {
        . $ConfigFile
    } else {
        Write-Error "找不到設定檔: $ConfigFile"
        exit 1
    }
}

# 確保日誌目錄存在
if (-not (Test-Path $LogDir)) {
    New-Item -ItemType Directory -Path $LogDir -Force | Out-Null
}

$LogFile = Join-Path $LogDir "watcher.log"

function Write-Log {
    param([string]$Message, [string]$Level = "INFO")
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $logEntry = "[$timestamp] [$Level] $Message"
    Add-Content -Path $LogFile -Value $logEntry
    Write-Host $logEntry
}

Write-Log "========== pCloud Watcher 啟動 =========="
Write-Log "監控路徑: $WatchPath"
Write-Log "遠端路徑: $RemotePath"
Write-Log "同步延遲: $SyncDelay 秒"

# 檢查監控路徑是否存在
if (-not (Test-Path $WatchPath)) {
    Write-Log "錯誤: 監控路徑不存在: $WatchPath" "ERROR"
    exit 1
}

# 建立 FileSystemWatcher
$watcher = New-Object System.IO.FileSystemWatcher
$watcher.Path = $WatchPath
$watcher.IncludeSubdirectories = $true
$watcher.EnableRaisingEvents = $true

# 過濾的事件（排除某些副檔名）
$watcher.NotifyFilter = [System.IO.NotifyFilters]::LastWrite -bor [System.IO.NotifyFilters]::FileName -bor [System.IO.NotifyFilters]::DirectoryName

# 最後觸發時間
$LastTriggerTime = Get-Date
$TriggerLock = New-Object System.Threading.Lock
$PendingSync = $false

# 事件處理器
$action = {
    $details = $Event.SourceEventArgs
    $name = $details.Name
    $changeType = $details.ChangeType
    $timestamp = $Event.TimeGenerated
    
    # 排除監控腳本本身
    if ($name -like "*pcloud-sync*") {
        return
    }
    
    # 排除特定資料夾
    $excluded = $false
    foreach ($ex in $ExcludeFolders) {
        if ($name -like "*$ex*") {
            $excluded = $true
            break
        }
    }
    if ($excluded) { return }
    
    Write-Host "[$changeType] $name"
    
    # 寫入觸發檔案
    $triggerContent = @"
Change detected: $changeType
Time: $(Get-Date -Format "yyyy-MM-dd HH:mm:ss")
File: $name
"@
    $triggerContent | Out-File -FilePath $TriggerFile -Append
}

# 註冊事件
$changeEvent = Register-ObjectEvent $watcher "Changed" -Action $action
$createEvent = Register-ObjectEvent $watcher "Created" -Action $action
$renameEvent = Register-ObjectEvent $watcher "Renamed" -Action $action

Write-Log "監控已啟動，等待檔案變更... (按 Ctrl+C 停止)"

# 保持執行
try {
    while ($true) {
        Start-Sleep -Seconds 1
        
        # 檢查觸發檔案
        if (Test-Path $TriggerFile) {
            $fileInfo = Get-Item $TriggerFile
            if ($fileInfo.LastWriteTime -gt $LastTriggerTime) {
                $LastTriggerTime = $fileInfo.LastWriteTime
                
                # 延遲後執行同步
                Start-Sleep -Seconds $SyncDelay
                
                Write-Log "觸發同步..."
                & $SyncScript
                
                # 清理觸發檔案
                Remove-Item $TriggerFile -Force -ErrorAction SilentlyContinue
            }
        }
    }
} finally {
    # 清理
    Unregister-Event -SubscriptionId $changeEvent.Id -ErrorAction SilentlyContinue
    Unregister-Event -SubscriptionId $createEvent.Id -ErrorAction SilentlyContinue
    Unregister-Event -SubscriptionId $renameEvent.Id -ErrorAction SilentlyContinue
    $watcher.Dispose()
    Write-Log "========== pCloud Watcher 已停止 =========="
}