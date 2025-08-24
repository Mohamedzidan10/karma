# Karam ERP System Startup Script with New Ports
Write-Host "Starting Karam ERP System with new ports..." -ForegroundColor Green

# Function to stop processes on specific ports
function Stop-ProcessOnPort {
    param($Port)
    $processes = netstat -ano | findstr ":$Port "
    if ($processes) {
        $processes | ForEach-Object {
            $parts = $_ -split '\s+'
            $processId = $parts[-1]
            if ($processId -ne "0") {
                try {
                    Stop-Process -Id $processId -Force -ErrorAction SilentlyContinue
                    Write-Host "Stopped process $processId on port $Port" -ForegroundColor Yellow
                } catch {
                    Write-Host "Could not stop process $processId on port $Port" -ForegroundColor Red
                }
            }
        }
    }
}

# Stop processes on ports 5001 and 5174
Write-Host "Clearing ports..." -ForegroundColor Yellow
Stop-ProcessOnPort 5001
Stop-ProcessOnPort 5174

Start-Sleep -Seconds 2

# Start Backend API on port 5001
Write-Host "Starting Backend API on port 5001..." -ForegroundColor Cyan
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd D:\karmaAPI; dotnet run --project Karam.API/Karam.API.csproj --urls 'http://localhost:5001'"

Start-Sleep -Seconds 5

# Start Frontend on port 5174
Write-Host "Starting Frontend on port 5174..." -ForegroundColor Cyan
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd D:\karmaAPI\karam-frontend; npm run dev -- --port 5174"

Start-Sleep -Seconds 10

# Check system status
Write-Host "`nChecking system status..." -ForegroundColor Green

$backendStatus = $false
$frontendStatus = $false

try {
    $backendResponse = Invoke-WebRequest -Uri "http://localhost:5001/health" -Method Get -TimeoutSec 5 -ErrorAction SilentlyContinue
    if ($backendResponse.StatusCode -eq 200) {
        $backendStatus = $true
    }
} catch {
    # Backend might not have health endpoint, try swagger
    try {
        $swaggerResponse = Invoke-WebRequest -Uri "http://localhost:5001/swagger" -Method Get -TimeoutSec 5 -ErrorAction SilentlyContinue
        if ($swaggerResponse.StatusCode -eq 200) {
            $backendStatus = $true
        }
    } catch {
        $backendStatus = $false
    }
}

try {
    $frontendResponse = Invoke-WebRequest -Uri "http://localhost:5174" -Method Get -TimeoutSec 5 -ErrorAction SilentlyContinue
    if ($frontendResponse.StatusCode -eq 200) {
        $frontendStatus = $true
    }
} catch {
    $frontendStatus = $false
}

Write-Host "`nSystem Status:" -ForegroundColor White
if ($backendStatus) {
    Write-Host "✅ Backend API is running" -ForegroundColor Green
} else {
    Write-Host "❌ Backend API is not responding" -ForegroundColor Red
}

if ($frontendStatus) {
    Write-Host "✅ Frontend is running" -ForegroundColor Green
} else {
    Write-Host "❌ Frontend is not responding" -ForegroundColor Red
}

Write-Host "`nSystem URLs:" -ForegroundColor White
Write-Host "Backend API: http://localhost:5001" -ForegroundColor Cyan
Write-Host "API Documentation: http://localhost:5001/swagger" -ForegroundColor Cyan
Write-Host "Frontend App: http://localhost:5174" -ForegroundColor Cyan

if ($backendStatus -and $frontendStatus) {
    Write-Host "`n🎉 System is running successfully!" -ForegroundColor Green
} else {
    Write-Host "`n⚠️ Some services may not be running properly" -ForegroundColor Yellow
    Write-Host "Check the terminal windows for any error messages" -ForegroundColor Yellow
}

Write-Host "`nTo stop the system, close the terminal windows or press Ctrl+C in each window" -ForegroundColor Yellow 