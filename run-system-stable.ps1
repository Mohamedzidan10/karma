# Stable Karam ERP System Startup Script
Write-Host "Starting Karam ERP System..." -ForegroundColor Green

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

# Stop processes on ports 5000 and 5173
Write-Host "Clearing ports..." -ForegroundColor Yellow
Stop-ProcessOnPort 5000
Stop-ProcessOnPort 5173

Start-Sleep -Seconds 3

# Start Backend API
Write-Host "Starting Backend API..." -ForegroundColor Cyan
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd D:\karmaAPI; dotnet run --project Karam.API/Karam.API.csproj --urls 'http://localhost:5000'"

Start-Sleep -Seconds 10

# Start Frontend
Write-Host "Starting Frontend..." -ForegroundColor Cyan
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd D:\karmaAPI\karam-frontend; npm run dev"

Start-Sleep -Seconds 15

# Check if services are running
Write-Host "`nChecking system status..." -ForegroundColor Magenta

$backendRunning = $false
$frontendRunning = $false

try {
    $response = Invoke-WebRequest -Uri "http://localhost:5000/health" -Method Get -TimeoutSec 5 -ErrorAction SilentlyContinue
    if ($response.StatusCode -eq 200) {
        $backendRunning = $true
        Write-Host "✅ Backend API is running on http://localhost:5000" -ForegroundColor Green
    }
} catch {
    Write-Host "❌ Backend API is not responding" -ForegroundColor Red
}

try {
    $response = Invoke-WebRequest -Uri "http://localhost:5173" -Method Get -TimeoutSec 5 -ErrorAction SilentlyContinue
    if ($response.StatusCode -eq 200) {
        $frontendRunning = $true
        Write-Host "✅ Frontend is running on http://localhost:5173" -ForegroundColor Green
    }
} catch {
    Write-Host "❌ Frontend is not responding" -ForegroundColor Red
}

Write-Host "`nSystem Status:" -ForegroundColor Magenta
Write-Host "Backend API: http://localhost:5000" -ForegroundColor White
Write-Host "Frontend App: http://localhost:5173" -ForegroundColor White
Write-Host "API Documentation: http://localhost:5000/swagger" -ForegroundColor White

if ($backendRunning -and $frontendRunning) {
    Write-Host "`n🎉 System started successfully!" -ForegroundColor Green
    Write-Host "You can now access the application at http://localhost:5173" -ForegroundColor Cyan
} else {
    Write-Host "`n⚠️ Some services may not be running properly" -ForegroundColor Yellow
    Write-Host "Check the terminal windows for any error messages" -ForegroundColor Yellow
}

Write-Host "`nTo stop the system, close the terminal windows or press Ctrl+C in each window" -ForegroundColor Yellow 