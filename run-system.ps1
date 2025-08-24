# Karam ERP System - Simple Startup Script
Write-Host "🚀 تشغيل نظام Karam ERP" -ForegroundColor Green

# Function to check if port is in use
function Test-PortInUse {
    param($Port)
    try {
        $connection = Test-NetConnection -ComputerName localhost -Port $Port -InformationLevel Quiet -WarningAction SilentlyContinue
        return $connection
    } catch {
        return $false
    }
}

# Clean up any existing processes
Write-Host "🔄 تنظيف العمليات السابقة..." -ForegroundColor Yellow
Get-Job | Stop-Job -ErrorAction SilentlyContinue
Get-Job | Remove-Job -ErrorAction SilentlyContinue

# Start Backend in new window
Write-Host "🖥️ تشغيل الخادم الخلفي..." -ForegroundColor Cyan
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$PWD'; dotnet run --project Karam.API/Karam.API.csproj --urls 'http://localhost:5000'"

# Wait for backend to start
Write-Host "⏳ انتظار تشغيل الخادم الخلفي..." -ForegroundColor Yellow
$backendReady = $false
for ($i = 1; $i -le 30; $i++) {
    Start-Sleep -Seconds 1
    if (Test-PortInUse -Port 5000) {
        $backendReady = $true
        break
    }
    Write-Host "." -NoNewline -ForegroundColor Yellow
}

if ($backendReady) {
    Write-Host "`n✅ الخادم الخلفي يعمل على http://localhost:5000" -ForegroundColor Green
} else {
    Write-Host "`n❌ فشل في تشغيل الخادم الخلفي" -ForegroundColor Red
}

# Start Frontend in new window
Write-Host "🎨 تشغيل الواجهة الأمامية..." -ForegroundColor Cyan
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$PWD/karam-frontend'; npm run dev"

# Wait for frontend to start
Write-Host "⏳ انتظار تشغيل الواجهة الأمامية..." -ForegroundColor Yellow
$frontendReady = $false
for ($i = 1; $i -le 20; $i++) {
    Start-Sleep -Seconds 1
    if ((Test-PortInUse -Port 5173) -or (Test-PortInUse -Port 5174)) {
        $frontendReady = $true
        break
    }
    Write-Host "." -NoNewline -ForegroundColor Yellow
}

if ($frontendReady) {
    $frontendPort = if ((Test-PortInUse -Port 5173)) { 5173 } else { 5174 }
    Write-Host "`n✅ الواجهة الأمامية تعمل على http://localhost:$frontendPort" -ForegroundColor Green
} else {
    Write-Host "`n❌ فشل في تشغيل الواجهة الأمامية" -ForegroundColor Red
}

# System Status
Write-Host "`n📊 حالة النظام:" -ForegroundColor Magenta
Write-Host "🖥️ Backend API: http://localhost:5000" -ForegroundColor White
Write-Host "🎨 Frontend App: http://localhost:$frontendPort" -ForegroundColor White
Write-Host "📚 API Documentation: http://localhost:5000/swagger" -ForegroundColor White

# Test API Health
Write-Host "`n🏥 فحص صحة النظام..." -ForegroundColor Yellow
try {
    $response = Invoke-RestMethod -Uri "http://localhost:5000/health" -Method Get -TimeoutSec 5 -ErrorAction Stop
    Write-Host "✅ النظام يعمل بشكل صحيح - الحالة: $response" -ForegroundColor Green
} catch {
    Write-Host "⚠️ لا يمكن الوصول لنقطة فحص الصحة" -ForegroundColor Yellow
}

# Login Information
Write-Host "`n🔐 بيانات الدخول:" -ForegroundColor Cyan
Write-Host "👤 اسم المستخدم: admin" -ForegroundColor White
Write-Host "🔑 كلمة المرور: Admin123!" -ForegroundColor White

Write-Host "`n🎉 تم تشغيل النظام بنجاح!" -ForegroundColor Green
Write-Host "📝 To stop the system, close the opened PowerShell windows" -ForegroundColor Yellow 