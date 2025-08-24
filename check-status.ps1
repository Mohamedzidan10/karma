Write-Host "=== Karam ERP System Status ===" -ForegroundColor Cyan

# Check Backend
try {
    Invoke-WebRequest -Uri "http://localhost:5000/health" -Method Get -TimeoutSec 5 | Out-Null
    Write-Host "✅ Backend API: http://localhost:5000" -ForegroundColor Green
} catch {
    Write-Host "❌ Backend API: NOT RESPONDING" -ForegroundColor Red
}

# Check Frontend - Check multiple ports
$frontendPorts = @(3000, 3001, 3002, 3003, 3004, 5173)
$frontendUrl = $null

foreach ($port in $frontendPorts) {
    try {
        Invoke-WebRequest -Uri "http://localhost:$port" -Method Get -TimeoutSec 3 | Out-Null
        $frontendUrl = "http://localhost:$port"
        break
    } catch {
        continue
    }
}

if ($frontendUrl) {
    Write-Host "✅ Frontend: $frontendUrl" -ForegroundColor Green
} else {
    Write-Host "❌ Frontend: NOT RESPONDING" -ForegroundColor Red
}

# Check Ports
Write-Host "`n=== Port Status ===" -ForegroundColor Yellow
$ports = @{5000="Backend API"}
foreach ($port in $ports.Keys) {
    $processes = netstat -ano | findstr ":$port "
    if ($processes) {
        Write-Host "✅ Port $port ($($ports[$port])): RUNNING" -ForegroundColor Green
    } else {
        Write-Host "❌ Port $port ($($ports[$port])): NOT RUNNING" -ForegroundColor Red
    }
}

# Check Frontend Port
if ($frontendUrl) {
    $frontendPort = ($frontendUrl -split ":")[-1]
    $processes = netstat -ano | findstr ":$frontendPort "
    if ($processes) {
        Write-Host "✅ Port $frontendPort (Frontend): RUNNING" -ForegroundColor Green
    } else {
        Write-Host "❌ Port $frontendPort (Frontend): NOT RUNNING" -ForegroundColor Red
    }
}

Write-Host "`n=== Access URLs ===" -ForegroundColor Magenta
if ($frontendUrl) {
    Write-Host "Application: $frontendUrl" -ForegroundColor White
} else {
    Write-Host "Application: http://localhost:3000 (or 3001-3004, 5173)" -ForegroundColor White
}
Write-Host "API Docs: http://localhost:5000/swagger" -ForegroundColor White
Write-Host "Health Check: http://localhost:5000/health" -ForegroundColor White 