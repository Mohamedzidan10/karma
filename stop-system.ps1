# Karam ERP System Shutdown Script
Write-Host "🛑 إيقاف نظام Karam ERP" -ForegroundColor Red

# Stop all background jobs
Write-Host "🔄 إيقاف المهام الخلفية..." -ForegroundColor Yellow
Get-Job | Stop-Job
Get-Job | Remove-Job

# Kill processes on specific ports
Write-Host "🔌 إيقاف العمليات على المنافذ..." -ForegroundColor Yellow

# Function to kill process on port
function Stop-ProcessOnPort {
    param($Port)
    $processes = netstat -ano | findstr ":$Port " | ForEach-Object {
        $parts = $_ -split '\s+'
        if ($parts[1] -like "*:$Port") {
            $parts[-1]
        }
    }
    
    foreach ($processId in $processes) {
        try {
            Stop-Process -Id $processId -Force -ErrorAction SilentlyContinue
            Write-Host "✅ تم إيقاف العملية $processId على المنفذ $Port" -ForegroundColor Green
        } catch {
            Write-Host "⚠️ لا يمكن إيقاف العملية $processId" -ForegroundColor Yellow
        }
    }
}

# Stop processes on ports 5000 and 3000
Stop-ProcessOnPort -Port 5000
Stop-ProcessOnPort -Port 3000

# Kill any remaining dotnet/node processes related to the project
Write-Host "🔄 إيقاف العمليات المتبقية..." -ForegroundColor Yellow
Get-Process | Where-Object {
    ($_.ProcessName -eq "dotnet" -and $_.Path -like "*karmaAPI*") -or
    ($_.ProcessName -eq "node" -and $_.Path -like "*karmaAPI*")
} | Stop-Process -Force -ErrorAction SilentlyContinue

# Wait a moment
Start-Sleep -Seconds 2

# Verify shutdown
Write-Host "🔍 التحقق من الإيقاف..." -ForegroundColor Yellow
$port5000 = Test-NetConnection -ComputerName localhost -Port 5000 -InformationLevel Quiet -WarningAction SilentlyContinue
$port3000 = Test-NetConnection -ComputerName localhost -Port 3000 -InformationLevel Quiet -WarningAction SilentlyContinue

if (-not $port5000) {
    Write-Host "✅ تم إيقاف الخادم الخلفي (المنفذ 5000)" -ForegroundColor Green
} else {
    Write-Host "⚠️ الخادم الخلفي لا يزال يعمل" -ForegroundColor Yellow
}

if (-not $port3000) {
    Write-Host "✅ تم إيقاف الواجهة الأمامية (المنفذ 3000)" -ForegroundColor Green
} else {
    Write-Host "⚠️ الواجهة الأمامية لا تزال تعمل" -ForegroundColor Yellow
}

Write-Host "🎉 تم إيقاف النظام بنجاح!" -ForegroundColor Green 