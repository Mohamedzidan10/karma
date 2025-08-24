# Test script for Karam API
$baseUrl = "http://localhost:5102"

Write-Host "Testing Karam API..." -ForegroundColor Green

# Test 1: Check if API is running
Write-Host "`n1. Testing API availability..." -ForegroundColor Yellow
try {
    $response = Invoke-RestMethod -Uri "$baseUrl/swagger" -Method Get
    Write-Host "✓ API is running" -ForegroundColor Green
} catch {
    Write-Host "✗ API is not running: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

# Test 2: Test authentication endpoint
Write-Host "`n2. Testing authentication endpoint..." -ForegroundColor Yellow
$loginData = @{
    UserNameOrEmail = "admin@example.com"
    Password = "Admin123!"
} | ConvertTo-Json

try {
    $response = Invoke-RestMethod -Uri "$baseUrl/api/users/authenticate" -Method Post -Body $loginData -ContentType "application/json"
    Write-Host "✓ Authentication endpoint working" -ForegroundColor Green
    if ($response.token) {
        Write-Host ("  Token received: " + $response.token.Substring(0, 20) + "...") -ForegroundColor Gray
    } else {
        Write-Host "  No token received!" -ForegroundColor Red
    }
} catch {
    Write-Host "✗ Authentication failed: $($_.Exception.Message)" -ForegroundColor Red
}

# Test 3: Test roles endpoint
Write-Host "`n3. Testing roles endpoint..." -ForegroundColor Yellow
try {
    $response = Invoke-RestMethod -Uri "$baseUrl/api/roles" -Method Get
    Write-Host "✓ Roles endpoint working" -ForegroundColor Green
    Write-Host ("  Found " + $response.Count + " roles") -ForegroundColor Gray
} catch {
    Write-Host "✗ Roles endpoint failed: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`nAPI testing completed!" -ForegroundColor Green 