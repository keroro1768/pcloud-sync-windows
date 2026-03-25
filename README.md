# pcloud-sync-windows

pCloud 即時同步工具 - Windows 原生版本

使用 PowerShell FileSystemWatcher 實現真正的檔案變更監控。

## 功能

- ✅ 真正的即時同步（檔案變更觸發）
- ✅ Windows 原生，無需額外 Python 環境
- ✅ 開機自動啟動（Windows Task Scheduler）
- ✅ 記錄日誌到 `logs` 目錄

## 安裝

### 1. 以管理員身份執行

```powershell
.\install.bat
```

這會：
- 建立排程任務（開機時啟動）
- 創建啟動捷徑

### 2. 手動啟動

```powershell
.\start.ps1
```

## 移除

```powershell
.\uninstall.bat
```

## 設定

編輯 `config.ps1`：

```powershell
# 本地監控路徑
$WatchPath = "D:\Project"

# pCloud 遠端路徑
$RemotePath = "/CaroSpace/Project"

# pCloud 帳號
$Username = "your_email@gmail.com"
$Password = "your_password"

# 同步延遲（秒）
$SyncDelay = 3
```

## 架構

```
pcloud-sync-windows/
├── config.ps1           # 設定檔
├── sync.ps1            # 同步核心腳本
├── watcher.ps1         # 檔案監控腳本
├── start.ps1           # 啟動腳本
├── install.bat         # 安裝腳本
├── uninstall.bat       # 移除腳本
├── logs/               # 日誌目錄
└── README.md
```

## 運作原理

1. `watcher.ps1` 使用 PowerShell FileSystemWatcher 監控資料夾
2. 偵測到變更時，寫入觸發檔案
3. `start.ps1` 背景執行緒定期檢查觸發檔案
4. 有變更時執行 `sync.ps1` 同步到 pCloud

## 狀態檢查

```powershell
# 查看排程任務狀態
Get-ScheduledTask -TaskName "pCloudSync"

# 查看日誌
Get-Content logs\sync.log -Tail 20
```