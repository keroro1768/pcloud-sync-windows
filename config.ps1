# pCloud 同步設定

# 本地監控路徑
$WatchPath = "D:\Project"

# pCloud 遠端路徑
$RemotePath = "/CaroSpace/Project"

# pCloud 帳號
$Username = "keroroTW1768@gmail.com"
$Password = "Keroro@925pcloud"

# 同步延遲（秒），避免連續變動造成頻繁同步
$SyncDelay = 3

# 排除的資料夾
$ExcludeFolders = @('.git', '__pycache__', 'node_modules', '.vs')

# 同步程式路徑
$ScriptPath = $PSScriptRoot
if (-not $ScriptPath) {
    $ScriptPath = Split-Path -Parent $MyInvocation.MyCommand.Path
}
$SyncScript = Join-Path $ScriptPath "sync.ps1"

# 觸發檔案
$TriggerFile = "$env:TEMP\pcloud_sync_trigger.txt"

# 日誌目錄
$LogDir = Join-Path $ScriptPath "logs"