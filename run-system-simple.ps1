# Simple Karam ERP System Startup Script
Write-Host "Starting Karam ERP System..." -ForegroundColor Green

# Kill any existing processes
Write-Host "Stopping existing processes..." -ForegroundColor Yellow
Get-Process | Where-Object {$_.ProcessName -like "*dotnet*" -and $_.MainWindowTitle -like "*Karam*"} | Stop-Process -Force -ErrorAction SilentlyContinue
Get-Process | Where-Object {$_.ProcessName -like "*node*" -and $_.MainWindowTitle -like "*vite*"} | Stop-Process -Force -ErrorAction SilentlyContinue

Start-Sleep -Seconds 2

# Start Backend API
Write-Host "Starting Backend API..." -ForegroundColor Cyan
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd D:\karmaAPI; dotnet run --project Karam.API/Karam.API.csproj --urls 'http://localhost:5000'"

Start-Sleep -Seconds 5

# Start Frontend
Write-Host "Starting Frontend..." -ForegroundColor Cyan
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd D:\karmaAPI\karam-frontend; npm run dev"

Start-Sleep -Seconds 10

Write-Host "`nSystem Status:" -ForegroundColor Magenta
Write-Host "Backend API: http://localhost:5000" -ForegroundColor White
Write-Host "Frontend App: http://localhost:5173" -ForegroundColor White
Write-Host "API Documentation: http://localhost:5000/swagger" -ForegroundColor White

Write-Host "`nSystem started successfully!" -ForegroundColor Green
Write-Host "Check the new terminal windows for each service." -ForegroundColor Yellow 