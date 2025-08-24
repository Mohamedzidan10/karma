# Karam ERP System - Comprehensive Fix and Run Script
Write-Host "=== Karam ERP System - Comprehensive Fix and Run ===" -ForegroundColor Cyan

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

# Function to check if SQL Server is running
function Test-SqlServerConnection {
    try {
        $result = sqlcmd -S DESKTOP-Q83Q4LV -U admin -P hgslduhgfwdv -Q "SELECT 1" -h -1
        if ($LASTEXITCODE -eq 0) {
            Write-Host "✅ SQL Server connection successful" -ForegroundColor Green
            return $true
        } else {
            Write-Host "❌ SQL Server connection failed" -ForegroundColor Red
            return $false
        }
    } catch {
        Write-Host "❌ SQL Server connection error: $_" -ForegroundColor Red
        return $false
    }
}

# Function to check if database exists
function Test-DatabaseExists {
    try {
        $result = sqlcmd -S DESKTOP-Q83Q4LV -U admin -P hgslduhgfwdv -Q "SELECT name FROM sys.databases WHERE name = 'karma'" -h -1
        if ($result -and $result.Contains("karma")) {
            Write-Host "✅ Database 'karma' exists" -ForegroundColor Green
            return $true
        } else {
            Write-Host "❌ Database 'karma' does not exist" -ForegroundColor Red
            return $false
        }
    } catch {
        Write-Host "❌ Database check error: $_" -ForegroundColor Red
        return $false
    }
}

# Function to create database if it doesn't exist
function Create-DatabaseIfNotExists {
    try {
        $result = sqlcmd -S DESKTOP-Q83Q4LV -U admin -P hgslduhgfwdv -Q "IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = 'karma') CREATE DATABASE karma"
        if ($LASTEXITCODE -eq 0) {
            Write-Host "✅ Database created or already exists" -ForegroundColor Green
        } else {
            Write-Host "❌ Failed to create database" -ForegroundColor Red
        }
    } catch {
        Write-Host "❌ Database creation error: $_" -ForegroundColor Red
    }
}

# Function to run database migrations
function Run-DatabaseMigrations {
    Write-Host "Running database migrations..." -ForegroundColor Yellow
    try {
        dotnet ef database update --project Karam.Infrastructure --startup-project Karam.API
        if ($LASTEXITCODE -eq 0) {
            Write-Host "✅ Database migrations completed successfully" -ForegroundColor Green
        } else {
            Write-Host "❌ Database migrations failed" -ForegroundColor Red
        }
    } catch {
        Write-Host "❌ Migration error: $_" -ForegroundColor Red
    }
}

# Function to install Redis (if not available)
function Install-RedisIfNeeded {
    Write-Host "Checking Redis availability..." -ForegroundColor Yellow
    try {
        $redisTest = redis-cli ping 2>$null
        if ($LASTEXITCODE -eq 0) {
            Write-Host "✅ Redis is available" -ForegroundColor Green
            return $true
        } else {
            Write-Host "⚠️ Redis not available - will use in-memory cache" -ForegroundColor Yellow
            return $false
        }
    } catch {
        Write-Host "⚠️ Redis not available - will use in-memory cache" -ForegroundColor Yellow
        return $false
    }
}

# Function to build the project
function Build-Project {
    Write-Host "Building project..." -ForegroundColor Yellow
    try {
        dotnet build Karam.API/Karam.API.csproj --verbosity quiet
        if ($LASTEXITCODE -eq 0) {
            Write-Host "✅ Project built successfully" -ForegroundColor Green
            return $true
        } else {
            Write-Host "❌ Project build failed" -ForegroundColor Red
            return $false
        }
    } catch {
        Write-Host "❌ Build error: $_" -ForegroundColor Red
        return $false
    }
}

# Function to install frontend dependencies
function Install-FrontendDependencies {
    Write-Host "Installing frontend dependencies..." -ForegroundColor Yellow
    try {
        Set-Location karam-frontend
        npm install --silent
        if ($LASTEXITCODE -eq 0) {
            Write-Host "✅ Frontend dependencies installed" -ForegroundColor Green
        } else {
            Write-Host "❌ Frontend dependencies installation failed" -ForegroundColor Red
        }
        Set-Location ..
    } catch {
        Write-Host "❌ Frontend installation error: $_" -ForegroundColor Red
        Set-Location ..
    }
}

# Main execution
Write-Host "Step 1: Clearing ports..." -ForegroundColor Magenta
Stop-ProcessOnPort 5000
Stop-ProcessOnPort 5173
Start-Sleep -Seconds 2

Write-Host "Step 2: Checking SQL Server..." -ForegroundColor Magenta
if (-not (Test-SqlServerConnection)) {
    Write-Host "❌ Cannot proceed without SQL Server" -ForegroundColor Red
    exit 1
}

Write-Host "Step 3: Checking database..." -ForegroundColor Magenta
if (-not (Test-DatabaseExists)) {
    Write-Host "Creating database..." -ForegroundColor Yellow
    Create-DatabaseIfNotExists
}

Write-Host "Step 4: Running migrations..." -ForegroundColor Magenta
Run-DatabaseMigrations

Write-Host "Step 5: Checking Redis..." -ForegroundColor Magenta
$redisAvailable = Install-RedisIfNeeded

Write-Host "Step 6: Building project..." -ForegroundColor Magenta
if (-not (Build-Project)) {
    Write-Host "❌ Cannot proceed without successful build" -ForegroundColor Red
    exit 1
}

Write-Host "Step 7: Installing frontend dependencies..." -ForegroundColor Magenta
Install-FrontendDependencies

Write-Host "Step 8: Starting services..." -ForegroundColor Magenta

# Start Backend API with error handling
Write-Host "Starting Backend API..." -ForegroundColor Cyan
$backendProcess = Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd D:\karmaAPI; dotnet run --project Karam.API/Karam.API.csproj --urls 'http://localhost:5000'" -PassThru

Start-Sleep -Seconds 15

# Start Frontend with error handling
Write-Host "Starting Frontend..." -ForegroundColor Cyan
$frontendProcess = Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd D:\karmaAPI\karam-frontend; npm run dev" -PassThru

Start-Sleep -Seconds 20

# Check if services are running
Write-Host "Step 9: Verifying services..." -ForegroundColor Magenta

$backendRunning = $false
$frontendRunning = $false

try {
    $response = Invoke-WebRequest -Uri "http://localhost:5000/health" -Method Get -TimeoutSec 10 -ErrorAction SilentlyContinue
    if ($response.StatusCode -eq 200) {
        $backendRunning = $true
        Write-Host "✅ Backend API is running on http://localhost:5000" -ForegroundColor Green
    }
} catch {
    Write-Host "❌ Backend API is not responding" -ForegroundColor Red
    Write-Host "Check the backend terminal for error messages" -ForegroundColor Yellow
}

try {
    $response = Invoke-WebRequest -Uri "http://localhost:5173" -Method Get -TimeoutSec 10 -ErrorAction SilentlyContinue
    if ($response.StatusCode -eq 200) {
        $frontendRunning = $true
        Write-Host "✅ Frontend is running on http://localhost:5173" -ForegroundColor Green
    }
} catch {
    Write-Host "❌ Frontend is not responding" -ForegroundColor Red
    Write-Host "Check the frontend terminal for error messages" -ForegroundColor Yellow
}

Write-Host "`n=== System Status ===" -ForegroundColor Magenta
Write-Host "Backend API: http://localhost:5000" -ForegroundColor White
Write-Host "Frontend App: http://localhost:5173" -ForegroundColor White
Write-Host "API Documentation: http://localhost:5000/swagger" -ForegroundColor White
Write-Host "Database: SQL Server (karma)" -ForegroundColor White
Write-Host "Cache: $($redisAvailable ? 'Redis' : 'In-Memory')" -ForegroundColor White

if ($backendRunning -and $frontendRunning) {
    Write-Host "`n🎉 System started successfully!" -ForegroundColor Green
    Write-Host "You can now access the application at http://localhost:5173" -ForegroundColor Cyan
} else {
    Write-Host "`n⚠️ Some services may not be running properly" -ForegroundColor Yellow
    Write-Host "Check the terminal windows for any error messages" -ForegroundColor Yellow
    Write-Host "Common issues:" -ForegroundColor Yellow
    Write-Host "- Database connection problems" -ForegroundColor Yellow
    Write-Host "- Missing dependencies" -ForegroundColor Yellow
    Write-Host "- Port conflicts" -ForegroundColor Yellow
}

Write-Host "`nTo stop the system, close the terminal windows or run: .\stop-system.ps1" -ForegroundColor Yellow 