# pCloud 同步核心腳本
# 由 watcher.ps1 或排程任務呼叫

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

$LogFile = Join-Path $LogDir "sync.log"
$ErrorLog = Join-Path $LogDir "error.log"

function Write-Log {
    param([string]$Message, [string]$Level = "INFO")
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $logEntry = "[$timestamp] [$Level] $Message"
    Add-Content -Path $LogFile -Value $logEntry
    Write-Host $logEntry
}

function Write-Error-Log {
    param([string]$Message)
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $logEntry = "[$timestamp] [ERROR] $Message"
    Add-Content -Path $ErrorLog -Value $logEntry
    Write-Log $Message "ERROR"
}

# 引入 pcloud Python 模組
$PythonScript = @"
import sys
import os
from pcloud import PyCloud

# 設定
PCLOUD_USERNAME = "$Username"
PCLOUD_PASSWORD = "$Password"
WATCH_PATH = r"$WatchPath"
REMOTE_PATH = "$RemotePath"

def get_pc():
    return PyCloud(PCLOUD_USERNAME, PCLOUD_PASSWORD)

def ensure_folder(path):
    pc = get_pc()
    parts = path.strip('/').split('/')
    current = ''
    for part in parts:
        current += '/' + part
        try:
            pc.createfolder(path=current)
        except:
            pass

def sync_folder(local_path, remote_path):
    if not os.path.exists(local_path):
        return
    
    pc = get_pc()
    
    try:
        ensure_folder(remote_path)
    except:
        pass
    
    for root, dirs, files in os.walk(local_path):
        dirs[:] = [d for d in dirs if not d.startswith('.')]
        
        rel_path = os.path.relpath(root, local_path)
        current_remote = remote_path if rel_path == '.' else remote_path + '/' + rel_path.replace('\\\\', '/')
        
        try:
            ensure_folder(current_remote)
        except:
            pass
        
        if files:
            file_paths = [os.path.join(root, f) for f in files]
            try:
                pc.uploadfile(files=file_paths, path=current_remote)
                print(f"[OK] {len(files)} files -> {os.path.basename(current_remote)}")
            except Exception as e:
                print(f"[ERROR] {e}")

def sync_project(local_base, remote_base):
    if not os.path.exists(local_base):
        print(f"[ERROR] Path not found: {local_base}")
        return
    
    try:
        ensure_folder(remote_base)
    except:
        pass
    
    for item in os.listdir(local_base):
        item_path = os.path.join(local_base, item)
        if os.path.isdir(item_path):
            sync_folder(item_path, f"{remote_base}/{item}")
    
    print("[DONE] All folders synced!")

if __name__ == "__main__":
    sync_project(WATCH_PATH, REMOTE_PATH)
"@

# 執行同步
Write-Log "開始同步: $WatchPath -> $RemotePath"

try {
    $result = python -c $PythonScript 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Log "同步完成"
    } else {
        Write-Error-Log "同步失敗: $result"
    }
} catch {
    Write-Error-Log "執行同步時發生錯誤: $_"
}

exit 0