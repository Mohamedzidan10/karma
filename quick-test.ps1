# Quick Test Script for Karam ERP System
Write-Host "=== Quick Test - Karam ERP System ===" -ForegroundColor Cyan

# Test SQL Server Connection
Write-Host "Testing SQL Server connection..." -ForegroundColor Yellow
try {
    $result = sqlcmd -S DESKTOP-Q83Q4LV -U admin -P hgslduhgfwdv -Q "SELECT 1" -h -1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ SQL Server: OK" -ForegroundColor Green
    } else {
        Write-Host "❌ SQL Server: FAILED" -ForegroundColor Red
    }
} catch {
    Write-Host "❌ SQL Server: ERROR" -ForegroundColor Red
}

# Test Database
Write-Host "Testing database..." -ForegroundColor Yellow
try {
    $result = sqlcmd -S DESKTOP-Q83Q4LV -U admin -P hgslduhgfwdv -Q "SELECT name FROM sys.databases WHERE name = 'karma'" -h -1
    if ($result -and $result.Contains("karma")) {
        Write-Host "✅ Database 'karma': EXISTS" -ForegroundColor Green
    } else {
        Write-Host "⚠️ Database 'karma': NOT FOUND" -ForegroundColor Yellow
    }
} catch {
    Write-Host "❌ Database check: ERROR" -ForegroundColor Red
}

# Test .NET Build
Write-Host "Testing .NET build..." -ForegroundColor Yellow
try {
    dotnet build Karam.API/Karam.API.csproj --verbosity quiet
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ .NET Build: OK" -ForegroundColor Green
    } else {
        Write-Host "❌ .NET Build: FAILED" -ForegroundColor Red
    }
} catch {
    Write-Host "❌ .NET Build: ERROR" -ForegroundColor Red
}

# Test Frontend Dependencies
Write-Host "Testing frontend dependencies..." -ForegroundColor Yellow
try {
    Set-Location karam-frontend
    if (Test-Path "node_modules") {
        Write-Host "✅ Frontend Dependencies: INSTALLED" -ForegroundColor Green
    } else {
        Write-Host "⚠️ Frontend Dependencies: NOT INSTALLED" -ForegroundColor Yellow
    }
    Set-Location ..
} catch {
    Write-Host "❌ Frontend check: ERROR" -ForegroundColor Red
    Set-Location ..
}

# Test Ports
Write-Host "Testing ports..." -ForegroundColor Yellow
$ports = @(5000, 5173)
foreach ($port in $ports) {
    $processes = netstat -ano | findstr ":$port "
    if ($processes) {
        Write-Host "⚠️ Port ${port}: IN USE" -ForegroundColor Yellow
    } else {
        Write-Host "✅ Port ${port}: AVAILABLE" -ForegroundColor Green
    }
}

Write-Host "`n=== Test Summary ===" -ForegroundColor Magenta
Write-Host "Run .\fix-and-run-system.ps1 to start the system" -ForegroundColor Cyan
Write-Host "Run .\stop-system.ps1 to stop the system" -ForegroundColor Cyan 