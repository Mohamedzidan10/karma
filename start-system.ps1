# Karam ERP System Startup Script
Write-Host "Starting Karam ERP System" -ForegroundColor Green

# Check if ports are available
Write-Host "Checking available ports..." -ForegroundColor Yellow

function Test-Port {
    param($Port)
    $connection = Test-NetConnection -ComputerName localhost -Port $Port -InformationLevel Quiet -WarningAction SilentlyContinue
    return $connection
}

# Kill existing processes on ports
Write-Host "Stopping existing processes..." -ForegroundColor Yellow
Get-Process | Where-Object {$_.ProcessName -eq "dotnet" -and $_.MainWindowTitle -like "*Karam*"} | Stop-Process -Force -ErrorAction SilentlyContinue
Get-Process | Where-Object {$_.ProcessName -eq "node" -and $_.MainWindowTitle -like "*vite*"} | Stop-Process -Force -ErrorAction SilentlyContinue

# Wait a moment
Start-Sleep -Seconds 2

# Start Backend API
Write-Host "Starting Backend API..." -ForegroundColor Cyan
$backendJob = Start-Job -ScriptBlock {
    Set-Location "D:\karmaAPI"
    dotnet run --project Karam.API/Karam.API.csproj --urls "http://localhost:5000"
}

# Wait for backend to start
Write-Host "Waiting for backend to start..." -ForegroundColor Yellow
Start-Sleep -Seconds 10

# Check if backend is running
$backendRunning = Test-Port -Port 5000
if ($backendRunning) {
    Write-Host "Backend is running on port 5000" -ForegroundColor Green
} else {
    Write-Host "Failed to start backend" -ForegroundColor Red
}

# Start Frontend
Write-Host "Starting Frontend..." -ForegroundColor Cyan
$frontendJob = Start-Job -ScriptBlock {
    Set-Location "D:\karmaAPI\karam-frontend"
    npm run dev -- --port 3000 --host
}

# Wait for frontend to start
Write-Host "Waiting for frontend to start..." -ForegroundColor Yellow
Start-Sleep -Seconds 15

# Check if frontend is running
$frontendRunning = Test-Port -Port 3000
if ($frontendRunning) {
    Write-Host "Frontend is running on port 3000" -ForegroundColor Green
} else {
    Write-Host "Failed to start frontend" -ForegroundColor Red
}

# System Status
Write-Host "`nSystem Status:" -ForegroundColor Magenta
Write-Host "Backend API: http://localhost:5000" -ForegroundColor White
Write-Host "Frontend App: http://localhost:3000" -ForegroundColor White
Write-Host "API Documentation: http://localhost:5000/swagger" -ForegroundColor White

# Health Check
Write-Host "`nHealth Check..." -ForegroundColor Yellow
try {
    $healthResponse = Invoke-RestMethod -Uri "http://localhost:5000/health" -Method Get -TimeoutSec 5
    Write-Host "System is healthy - Status: $healthResponse" -ForegroundColor Green
} catch {
    Write-Host "Could not reach health endpoint: $($_.Exception.Message)" -ForegroundColor Yellow
}

# Show running processes
Write-Host "`nRunning Processes:" -ForegroundColor Cyan
Get-Process | Where-Object {$_.ProcessName -like "*dotnet*" -or $_.ProcessName -like "*node*"} | 
    Select-Object ProcessName, Id, @{Name="Memory(MB)"; Expression={[math]::Round($_.WorkingSet/1MB,2)}} |
    Format-Table -AutoSize

# Show job status
Write-Host "`nJob Status:" -ForegroundColor Cyan
Write-Host "Backend Job: $($backendJob.State)" -ForegroundColor White
Write-Host "Frontend Job: $($frontendJob.State)" -ForegroundColor White

Write-Host "`nSystem started successfully!" -ForegroundColor Green
Write-Host "To stop, use: Get-Job | Stop-Job; Get-Job | Remove-Job" -ForegroundColor Yellow

# Keep jobs running
Write-Host "`nSystem is now running... Press Ctrl+C to stop" -ForegroundColor Magenta

try {
    while ($true) {
        Start-Sleep -Seconds 30
        
        # Check specific job status
        $backendJob = Get-Job -Id $backendJob.Id -ErrorAction SilentlyContinue
        $frontendJob = Get-Job -Id $frontendJob.Id -ErrorAction SilentlyContinue
        
        if ($backendJob.State -ne "Running" -or $frontendJob.State -ne "Running") {
            Write-Host "Some services stopped. Restarting..." -ForegroundColor Yellow
            Write-Host "Backend: $($backendJob.State), Frontend: $($frontendJob.State)" -ForegroundColor Yellow
            break
        }
        
        Write-Host "System running normally - $(Get-Date -Format 'HH:mm:ss')" -ForegroundColor Green
    }
} catch {
    Write-Host "`nStopping system..." -ForegroundColor Red
} finally {
    # Cleanup specific jobs
    if ($backendJob) { Stop-Job -Job $backendJob -ErrorAction SilentlyContinue }
    if ($frontendJob) { Stop-Job -Job $frontendJob -ErrorAction SilentlyContinue }
    if ($backendJob) { Remove-Job -Job $backendJob -ErrorAction SilentlyContinue }
    if ($frontendJob) { Remove-Job -Job $frontendJob -ErrorAction SilentlyContinue }
    Write-Host "System stopped successfully" -ForegroundColor Yellow
} 