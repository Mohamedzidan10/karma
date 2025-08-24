# Test Localization System
Write-Host "Testing Localization System..." -ForegroundColor Green

# Test 1: Check if API is running
Write-Host "`n1. Testing API endpoints..." -ForegroundColor Yellow

try {
    # Test supported languages
    $response = Invoke-RestMethod -Uri "http://localhost:5000/api/localization/supported" -Method GET
    Write-Host "✅ Supported languages endpoint works" -ForegroundColor Green
    Write-Host "   Languages: $($response | ConvertTo-Json)" -ForegroundColor Gray
} catch {
    Write-Host "❌ API not running or endpoint not available" -ForegroundColor Red
    Write-Host "   Please start the API first: dotnet run --project Karam.API" -ForegroundColor Yellow
}

# Test 2: Check translation files
Write-Host "`n2. Checking translation files..." -ForegroundColor Yellow

$enResx = "Karam.Application/Resources/SharedResource.en.resx"
$arResx = "Karam.Application/Resources/SharedResource.ar.resx"

if (Test-Path $enResx) {
    Write-Host "✅ English resource file exists" -ForegroundColor Green
} else {
    Write-Host "❌ English resource file missing" -ForegroundColor Red
}

if (Test-Path $arResx) {
    Write-Host "✅ Arabic resource file exists" -ForegroundColor Green
} else {
    Write-Host "❌ Arabic resource file missing" -ForegroundColor Red
}

# Test 3: Check frontend translation files
Write-Host "`n3. Checking frontend translation files..." -ForegroundColor Yellow

$enJson = "karam-frontend/src/i18n/locales/en.json"
$arJson = "karam-frontend/src/i18n/locales/ar.json"

if (Test-Path $enJson) {
    Write-Host "✅ Frontend English translation file exists" -ForegroundColor Green
} else {
    Write-Host "❌ Frontend English translation file missing" -ForegroundColor Red
}

if (Test-Path $arJson) {
    Write-Host "✅ Frontend Arabic translation file exists" -ForegroundColor Green
} else {
    Write-Host "❌ Frontend Arabic translation file missing" -ForegroundColor Red
}

# Test 4: Check migration
Write-Host "`n4. Checking database migration..." -ForegroundColor Yellow

$migrations = Get-ChildItem "Karam.Infrastructure/Migrations" -Filter "*AddLanguageFieldToUser*"
if ($migrations) {
    Write-Host "✅ Language field migration exists" -ForegroundColor Green
    Write-Host "   Migration: $($migrations[0].Name)" -ForegroundColor Gray
} else {
    Write-Host "❌ Language field migration missing" -ForegroundColor Red
}

# Test 5: Check build status
Write-Host "`n5. Checking build status..." -ForegroundColor Yellow

try {
    $buildResult = dotnet build --no-restore 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ Build successful" -ForegroundColor Green
    } else {
        Write-Host "❌ Build failed" -ForegroundColor Red
        Write-Host $buildResult -ForegroundColor Red
    }
} catch {
    Write-Host "❌ Build test failed" -ForegroundColor Red
}

Write-Host "`n🎉 Localization System Test Complete!" -ForegroundColor Green
Write-Host "`nNext steps:" -ForegroundColor Cyan
Write-Host "1. Start the API: dotnet run --project Karam.API" -ForegroundColor White
Write-Host "2. Test translation endpoints manually" -ForegroundColor White
Write-Host "3. Start frontend: cd karam-frontend && npm run dev" -ForegroundColor White
Write-Host "4. Test language switching in the UI" -ForegroundColor White 