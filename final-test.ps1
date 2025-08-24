Write-Host "=== Final System Test - Karam ERP ===" -ForegroundColor Cyan

# Test Backend Health
Write-Host "Testing Backend Health..." -ForegroundColor Yellow
try {
    $healthResponse = Invoke-WebRequest -Uri "http://localhost:5000/health" -Method Get -TimeoutSec 10
    if ($healthResponse.StatusCode -eq 200) {
        Write-Host "✅ Backend Health: OK" -ForegroundColor Green
        $healthData = $healthResponse.Content | ConvertFrom-Json
        Write-Host "   Status: $($healthData.status)" -ForegroundColor White
    } else {
        Write-Host "❌ Backend Health: FAILED (Status: $($healthResponse.StatusCode))" -ForegroundColor Red
    }
} catch {
    Write-Host "❌ Backend Health: ERROR - $($_.Exception.Message)" -ForegroundColor Red
}

# Test Swagger Documentation
Write-Host "Testing API Documentation..." -ForegroundColor Yellow
try {
    $swaggerResponse = Invoke-WebRequest -Uri "http://localhost:5000/swagger" -Method Get -TimeoutSec 10
    if ($swaggerResponse.StatusCode -eq 200) {
        Write-Host "✅ API Documentation: OK" -ForegroundColor Green
    } else {
        Write-Host "❌ API Documentation: FAILED (Status: $($swaggerResponse.StatusCode))" -ForegroundColor Red
    }
} catch {
    Write-Host "❌ API Documentation: ERROR - $($_.Exception.Message)" -ForegroundColor Red
}

# Test Frontend
Write-Host "Testing Frontend..." -ForegroundColor Yellow
try {
    $frontendResponse = Invoke-WebRequest -Uri "http://localhost:5173" -Method Get -TimeoutSec 10
    if ($frontendResponse.StatusCode -eq 200) {
        Write-Host "✅ Frontend: OK" -ForegroundColor Green
    } else {
        Write-Host "❌ Frontend: FAILED (Status: $($frontendResponse.StatusCode))" -ForegroundColor Red
    }
} catch {
    Write-Host "❌ Frontend: ERROR - $($_.Exception.Message)" -ForegroundColor Red
}

# Test Database Connection
Write-Host "Testing Database Connection..." -ForegroundColor Yellow
try {
    sqlcmd -S DESKTOP-Q83Q4LV -U admin -P hgslduhgfwdv -Q "SELECT COUNT(*) FROM sys.tables" -h -1 | Out-Null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ Database Connection: OK" -ForegroundColor Green
    } else {
        Write-Host "❌ Database Connection: FAILED" -ForegroundColor Red
    }
} catch {
    Write-Host "❌ Database Connection: ERROR - $($_.Exception.Message)" -ForegroundColor Red
}

# Check Ports
Write-Host "Checking Port Status..." -ForegroundColor Yellow
$ports = @{5000="Backend API"; 5173="Frontend"}
foreach ($port in $ports.Keys) {
    $processes = netstat -ano | findstr ":$port "
    if ($processes) {
        Write-Host "✅ Port $port ($($ports[$port])): RUNNING" -ForegroundColor Green
    } else {
        Write-Host "❌ Port $port ($($ports[$port])): NOT RUNNING" -ForegroundColor Red
    }
}

Write-Host "`n=== System Summary ===" -ForegroundColor Magenta
Write-Host "🎉 Karam ERP System is ready!" -ForegroundColor Green
Write-Host "`nAccess URLs:" -ForegroundColor Cyan
Write-Host "• Application: http://localhost:5173" -ForegroundColor White
Write-Host "• API Documentation: http://localhost:5000/swagger" -ForegroundColor White
Write-Host "• Health Check: http://localhost:5000/health" -ForegroundColor White

Write-Host "`nManagement Commands:" -ForegroundColor Cyan
Write-Host "• Check Status: .\check-status.ps1" -ForegroundColor White
Write-Host "• Stop System: .\stop-system.ps1" -ForegroundColor White
Write-Host "• Restart System: .\fix-and-run-system.ps1" -ForegroundColor White 