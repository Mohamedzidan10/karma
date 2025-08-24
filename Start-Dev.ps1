# PowerShell Script to Start Development Environment for Karam ERP

# --- Configuration ---
$backendProject = "Karam.API/Karam.API.csproj"
$frontendDir = "karam-frontend"

# --- Functions ---
function Write-Host-Styled {
    param(
        [string]$Message,
        [string]$Color
    )
    Write-Host "✅ $($Message)" -ForegroundColor $Color
}

# --- Main Logic ---
Write-Host-Styled "Starting Karam ERP Development Environment..." -Color "Cyan"
Write-Host "----------------------------------------------------"

# 1. Build Backend
Write-Host-Styled "Step 1: Building Backend Project..." -Color "Yellow"
dotnet build $backendProject
if ($LASTEXITCODE -ne 0) {
    Write-Host-Styled "Error: Backend build failed. Please fix the errors and try again." -Color "Red"
    exit 1
}
Write-Host-Styled "Backend build successful!" -Color "Green"
Write-Host "----------------------------------------------------"

# 2. Start Backend API
Write-Host-Styled "Step 2: Starting Backend API in a new terminal..." -Color "Yellow"
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd Karam.API; dotnet watch run"
Write-Host-Styled "Backend API is starting. Check the new terminal window." -Color "Green"
Write-Host "----------------------------------------------------"

# 3. Start Frontend
Write-Host-Styled "Step 3: Starting Frontend Development Server in a new terminal..." -Color "Yellow"
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd $frontendDir; npm install; npm run dev"
Write-Host-Styled "Frontend server is starting. Check the new terminal window." -Color "Green"
Write-Host "----------------------------------------------------"

Write-Host-Styled "All processes started. Your development environment should be ready shortly." -Color "Cyan"
Write-Host "Backend API will be on http://localhost:5102"
Write-Host "Frontend will be on http://localhost:5173 (or another available port)" 