Write-Host "=== Karam ERP System Status ===" -ForegroundColor Cyan

# Quick status check
$backendOk = $false
$frontendOk = $false

try {
    Invoke-WebRequest -Uri "http://localhost:5000/health" -Method Get -TimeoutSec 3 | Out-Null
    $backendOk = $true
} catch { }

try {
    Invoke-WebRequest -Uri "http://localhost:5173" -Method Get -TimeoutSec 3 | Out-Null
    $frontendOk = $true
} catch { }

# Display status
if ($backendOk) {
    Write-Host "✅ Backend API: http://localhost:5000" -ForegroundColor Green
} else {
    Write-Host "❌ Backend API: NOT RESPONDING" -ForegroundColor Red
}

if ($frontendOk) {
    Write-Host "✅ Frontend: http://localhost:5173" -ForegroundColor Green
} else {
    Write-Host "❌ Frontend: NOT RESPONDING" -ForegroundColor Red
}

# Check ports
$ports = @{5000="Backend"; 5173="Frontend"}
foreach ($port in $ports.Keys) {
    $processes = netstat -ano | findstr ":$port "
    if ($processes) {
        Write-Host "✅ Port $port ($($ports[$port])): RUNNING" -ForegroundColor Green
    } else {
        Write-Host "❌ Port $port ($($ports[$port])): NOT RUNNING" -ForegroundColor Red
    }
}

if ($backendOk -and $frontendOk) {
    Write-Host "`n🎉 System is running perfectly!" -ForegroundColor Green
    Write-Host "Access: http://localhost:5173" -ForegroundColor Cyan
} else {
    Write-Host "`n⚠️ Some services may have issues" -ForegroundColor Yellow
    Write-Host "Run .\fix-and-run-system.ps1 to restart" -ForegroundColor Yellow
} 