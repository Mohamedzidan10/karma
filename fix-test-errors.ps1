# Fix test errors script
Write-Host "Fixing test errors..."

# Fix GetAllRolesQueryHandlerTests.cs
$content = Get-Content "Karam.Tests/Handlers/GetAllRolesQueryHandlerTests.cs" -Raw
$content = $content -replace 'GetAllAsync\(\)', 'GetAllAsync(It.IsAny<CancellationToken>())'
Set-Content "Karam.Tests/Handlers/GetAllRolesQueryHandlerTests.cs" $content

# Fix GetAllUsersQueryHandlerTests.cs  
$content = Get-Content "Karam.Tests/Handlers/GetAllUsersQueryHandlerTests.cs" -Raw
$content = $content -replace 'GetAllAsync\(\)', 'GetAllAsync(It.IsAny<CancellationToken>())'
Set-Content "Karam.Tests/Handlers/GetAllUsersQueryHandlerTests.cs" $content

Write-Host "Test errors fixed!" 