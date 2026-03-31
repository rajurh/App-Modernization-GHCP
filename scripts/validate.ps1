# Pre-Deployment Validation Script
# Run this script to check if your environment is ready for Azure Container Apps deployment

$ErrorActionPreference = "Continue"
$validationPassed = $true

Write-Host "`n🔍 Azure Container Apps - Pre-Deployment Validation" -ForegroundColor Cyan
Write-Host "====================================================" -ForegroundColor Cyan

# Check 1: Current Directory
Write-Host "`n📁 Checking current directory..." -ForegroundColor Yellow
$currentDir = Get-Location
Write-Host "   Current: $currentDir" -ForegroundColor Gray

if (Test-Path ".\Dockerfile") {
    Write-Host "   ✅ Dockerfile found" -ForegroundColor Green
} else {
    Write-Host "   ❌ Dockerfile NOT found - Please run from solution root!" -ForegroundColor Red
    $validationPassed = $false
}

# Check 2: Infrastructure Files
Write-Host "`n🏗️ Checking infrastructure files..." -ForegroundColor Yellow
if (Test-Path ".\infra\main.bicep") {
    Write-Host "   ✅ Bicep template found" -ForegroundColor Green
} else {
    Write-Host "   ❌ Bicep template NOT found" -ForegroundColor Red
    $validationPassed = $false
}

if (Test-Path ".\infra\main.parameters.json") {
    Write-Host "   ✅ Parameters file found" -ForegroundColor Green
} else {
    Write-Host "   ⚠️ Parameters file NOT found (optional)" -ForegroundColor Yellow
}

# Check 3: Docker
Write-Host "`n🐳 Checking Docker..." -ForegroundColor Yellow
try {
    $dockerVersion = docker --version 2>$null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "   ✅ Docker installed: $dockerVersion" -ForegroundColor Green
        
        # Check if Docker daemon is running
        docker ps 2>$null | Out-Null
        if ($LASTEXITCODE -eq 0) {
            Write-Host "   ✅ Docker daemon is running" -ForegroundColor Green
        } else {
            Write-Host "   ❌ Docker daemon NOT running - Please start Docker Desktop" -ForegroundColor Red
            $validationPassed = $false
        }
    } else {
        Write-Host "   ❌ Docker NOT installed" -ForegroundColor Red
        $validationPassed = $false
    }
} catch {
    Write-Host "   ❌ Docker NOT found" -ForegroundColor Red
    $validationPassed = $false
}

# Check 4: Azure CLI
Write-Host "`n☁️ Checking Azure CLI..." -ForegroundColor Yellow
try {
    $azVersion = az --version 2>$null | Select-Object -First 1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "   ✅ Azure CLI installed" -ForegroundColor Green
        
        # Check if logged in
        $account = az account show 2>$null | ConvertFrom-Json
        if ($account) {
            Write-Host "   ✅ Logged in as: $($account.user.name)" -ForegroundColor Green
            Write-Host "   ✅ Subscription: $($account.name)" -ForegroundColor Green
        } else {
            Write-Host "   ⚠️ Not logged in - Run 'az login' before deployment" -ForegroundColor Yellow
        }
    } else {
        Write-Host "   ❌ Azure CLI NOT installed" -ForegroundColor Red
        $validationPassed = $false
    }
} catch {
    Write-Host "   ❌ Azure CLI NOT found" -ForegroundColor Red
    $validationPassed = $false
}

# Check 5: .NET SDK
Write-Host "`n🔧 Checking .NET SDK..." -ForegroundColor Yellow
try {
    $dotnetVersion = dotnet --version 2>$null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "   ✅ .NET SDK installed: $dotnetVersion" -ForegroundColor Green
        
        if ($dotnetVersion -like "10.*") {
            Write-Host "   ✅ .NET 10 detected" -ForegroundColor Green
        } elseif ($dotnetVersion -like "9.*") {
            Write-Host "   ⚠️ .NET 9 detected (may need Dockerfile update for .NET 10)" -ForegroundColor Yellow
        } else {
            Write-Host "   ⚠️ Older .NET version detected" -ForegroundColor Yellow
        }
    } else {
        Write-Host "   ⚠️ .NET SDK NOT installed (required for local builds)" -ForegroundColor Yellow
    }
} catch {
    Write-Host "   ⚠️ .NET SDK check failed" -ForegroundColor Yellow
}

# Check 6: Project Files
Write-Host "`n📦 Checking project files..." -ForegroundColor Yellow
if (Test-Path ".\src\eShopLite.StoreFx\eShopLite.StoreFx.csproj") {
    Write-Host "   ✅ Project file found" -ForegroundColor Green
} else {
    Write-Host "   ❌ Project file NOT found" -ForegroundColor Red
    $validationPassed = $false
}

# Check 7: Deployment Scripts
Write-Host "`n📜 Checking deployment scripts..." -ForegroundColor Yellow
if (Test-Path ".\scripts\deploy.ps1") {
    Write-Host "   ✅ PowerShell script found" -ForegroundColor Green
} else {
    Write-Host "   ⚠️ PowerShell script NOT found" -ForegroundColor Yellow
}

if (Test-Path ".\scripts\deploy.sh") {
    Write-Host "   ✅ Bash script found" -ForegroundColor Green
} else {
    Write-Host "   ⚠️ Bash script NOT found" -ForegroundColor Yellow
}

# Summary
Write-Host "`n====================================================" -ForegroundColor Cyan
if ($validationPassed) {
    Write-Host "✅ Validation PASSED - Ready to deploy!" -ForegroundColor Green
    Write-Host "`nNext steps:" -ForegroundColor Cyan
    Write-Host "1. Ensure you're logged in: az login" -ForegroundColor White
    Write-Host "2. Run deployment: .\scripts\deploy.ps1 -SubscriptionId `"YOUR_SUB_ID`"" -ForegroundColor White
    Write-Host "3. Or follow: docs\QUICKSTART.md" -ForegroundColor White
} else {
    Write-Host "❌ Validation FAILED - Please fix the issues above" -ForegroundColor Red
    Write-Host "`nCommon fixes:" -ForegroundColor Cyan
    Write-Host "• Make sure you're in the solution root directory" -ForegroundColor White
    Write-Host "• Install missing tools (Docker, Azure CLI)" -ForegroundColor White
    Write-Host "• Start Docker Desktop" -ForegroundColor White
    Write-Host "• Run: az login" -ForegroundColor White
    Write-Host "`nSee: docs\TROUBLESHOOTING.md for more help" -ForegroundColor White
}
Write-Host ""
