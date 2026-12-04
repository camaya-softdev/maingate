# Laravel WebSocket Background Runner

## 1. What Is This?
A PowerShell script (`start-websocket.ps1`) that automatically restarts and runs Laravel's WebSocket server (`php artisan websocket:serve`) silently in the background on Windows:

```powershell
$port = 6001
$workingDir = "C:\laragon\www\auto-gate-local"

# 1. Stop any process currently listening on port 6001
$existing = Get-NetTCPConnection -State Listen -LocalPort $port -ErrorAction SilentlyContinue

if ($existing) {
    $existing | Select-Object -ExpandProperty OwningProcess -Unique | ForEach-Object {
        Write-Host "Port $port is active (PID: $_). Stopping old process..." -ForegroundColor Yellow
        Stop-Process -Id $_ -Force -ErrorAction SilentlyContinue
    }
    Start-Sleep -Seconds 1
}

# 2. Start websocket service in background (Required.)
Start-Process -FilePath "php" -ArgumentList "artisan websocket:serve" -WorkingDirectory $workingDir -WindowStyle Hidden

# 3. Verify it actually bound to port 6001
Start-Sleep -Seconds 2
$started = Get-NetTCPConnection -State Listen -LocalPort $port -ErrorAction SilentlyContinue

if ($started) {
    Write-Host "SUCCESS: WebSocket server is live on port $port (PID: $($started[0].OwningProcess))!" -ForegroundColor Green
} else {
    Write-Host "FAILED: Process exited or did not bind to port $port. Run 'php artisan websocket:serve' manually to see the error." -ForegroundColor Red
}
```

---

## 2. Why Do We Need This?
* **Auto-Restart on Port Conflict:** Automatically stops any existing process occupying port `6001` before starting a fresh server—no manual PID lookup required.
* **Keeps WebSockets Alive:** Closing a normal terminal kills `php artisan websocket:serve` and breaks real-time features (live notifications, chat, updates). Running it via `Start-Process` keeps it alive even after you close PowerShell.
* **No Taskbar Clutter:** `-WindowStyle Hidden` runs the server quietly in the background without leaving an extra terminal window open.
* **Built-In Health Check:** Waits 2 seconds after launch and verifies that port `6001` is actively listening before reporting `SUCCESS`.

---

## 3. How to Use

### Setup (First Time Only)
1. Update `$workingDir` (and `$port`, if needed) at the top of `start-websocket.ps1` to match your Laravel project folder.
2. Allow PowerShell to run local scripts (run once):
   ```powershell
   Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
   ```

### Start / Restart the Server
```powershell
.\start-websocket.ps1
```
*(You can safely close PowerShell right after seeing the green `SUCCESS` message).*

### Check If It's Running (Port 6001)

**PowerShell**
```powershell
Get-NetTCPConnection -State Listen -LocalPort 6001
```

**Command Prompt / Git Bash**
```bash
netstat -ano | findstr :6001
```

### Stop the Server Manually
1. Find the process ID (`ProcessId`):
   ```powershell
   Get-CimInstance Win32_Process -Filter "Name = 'php.exe'" | Where-Object { \$_.CommandLine -like "*websocket:serve*" } | Select-Object ProcessId, CommandLine
   ```
2. Kill it using its `ProcessId`:
   ```powershell
   Stop-Process -Id <ProcessId> -Force
   ```

---

## 4. Important Notices
* **Safe to Re-Run Anytime:** Running `.\start-websocket.ps1` while the server is already active will safely terminate the old instance on port `6001` and launch a fresh one.
* **Restart After Code/`.env` Changes:** Like `queue:work`, the WebSocket server caches your app in memory. Re-run `.\start-websocket.ps1` whenever you update `.env` or broadcasting code.
* **Debugging Startup Failures:** Because `-WindowStyle Hidden` hides terminal output, if the script prints `FAILED` (or real-time features stop working), run `php artisan websocket:serve` directly in your terminal to view the exact error message.
* **Stops on Reboot:** If you restart Windows, you will need to run `.\start-websocket.ps1` again.
* **PHP PATH:** Make sure `php` is in your Windows System `PATH` (in Laragon: *Menu → Tools → Path → Add Laragon to Path*), or replace `"php"` in `-FilePath` with the full path to `php.exe`.
