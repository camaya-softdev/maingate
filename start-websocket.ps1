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
