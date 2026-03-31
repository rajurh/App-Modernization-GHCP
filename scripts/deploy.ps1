# Azure Container Apps - PowerShell Deployment Script
#
# Usage: 
#   Run this script from the solution root directory:
#   .\scripts\deploy.ps1 -SubscriptionId "YOUR_SUBSCRIPTION_ID"
#
# The script will automatically detect the solution root and locate required files.

param(
    [Parameter(Mandatory=$true)]
    [string]$SubscriptionId,
    
    [Parameter(Mandatory=$false)]
    [string]$ResourceGroupName = "eshoplite-rg",
    
    [Parameter(Mandatory=$false)]
    [string]$Location = "eastus",
    
    [Parameter(Mandatory=$false)]
    [string]$AcrName = "eshopliteacr",
    
    [Parameter(Mandatory=$false)]
    [string]$ImageName = "eshoplite-store",
    
    [Parameter(Mandatory=$false)]
    [string]$ImageTag = "latest"
)

$ErrorActionPreference = "Stop"

# Get script directory and solution root
$scriptPath = Split-Path -Parent $MyInvocation.MyCommand.Path
$solutionRoot = Split-Path -Parent $scriptPath

Write-Host "🚀 Starting Azure Container Apps Deployment" -ForegroundColor Cyan
Write-Host "=============================================" -ForegroundColor Cyan
Write-Host "Solution Root: $solutionRoot" -ForegroundColor Gray

# Step 1: Login and set subscription
Write-Host "`n📝 Step 1: Setting up Azure subscription..." -ForegroundColor Yellow
az account set --subscription $SubscriptionId
if ($LASTEXITCODE -ne 0) { 
    Write-Error "Failed to set subscription"
    exit 1
}
Write-Host "✅ Subscription set successfully" -ForegroundColor Green

# Step 2: Create Resource Group
Write-Host "`n📝 Step 2: Creating resource group..." -ForegroundColor Yellow
az group create --name $ResourceGroupName --location $Location --output none
if ($LASTEXITCODE -ne 0) { 
    Write-Error "Failed to create resource group"
    exit 1
}
Write-Host "✅ Resource group '$ResourceGroupName' created" -ForegroundColor Green

# Step 3: Create Azure Container Registry
Write-Host "`n📝 Step 3: Creating Azure Container Registry..." -ForegroundColor Yellow
az acr create `
    --resource-group $ResourceGroupName `
    --name $AcrName `
    --sku Basic `
    --admin-enabled true `
    --output none

if ($LASTEXITCODE -ne 0) { 
    Write-Error "Failed to create ACR"
    exit 1
}
Write-Host "✅ ACR '$AcrName' created successfully" -ForegroundColor Green

# Step 4: Login to ACR
Write-Host "`n📝 Step 4: Logging into ACR..." -ForegroundColor Yellow
az acr login --name $AcrName
if ($LASTEXITCODE -ne 0) { 
    Write-Error "Failed to login to ACR"
    exit 1
}
Write-Host "✅ Logged into ACR successfully" -ForegroundColor Green

# Step 5: Build Docker Image
Write-Host "`n📝 Step 5: Building Docker image..." -ForegroundColor Yellow

# Get script directory and navigate to solution root
$scriptPath = Split-Path -Parent $MyInvocation.MyCommand.Path
$solutionRoot = Split-Path -Parent $scriptPath
Set-Location $solutionRoot

Write-Host "   Current directory: $solutionRoot" -ForegroundColor Gray

# Check if Dockerfile exists
if (-not (Test-Path "Dockerfile")) {
    Write-Error "Dockerfile not found in $solutionRoot. Please ensure Dockerfile exists in the solution root."
    exit 1
}

$fullImageName = "${AcrName}.azurecr.io/${ImageName}:${ImageTag}"
Write-Host "   Building image: $fullImageName" -ForegroundColor Gray

docker build -t $fullImageName .
if ($LASTEXITCODE -ne 0) { 
    Write-Error "Failed to build Docker image"
    exit 1
}
Write-Host "✅ Docker image built: $fullImageName" -ForegroundColor Green

# Step 6: Push to ACR
Write-Host "`n📝 Step 6: Pushing image to ACR..." -ForegroundColor Yellow
docker push $fullImageName
if ($LASTEXITCODE -ne 0) { 
    Write-Error "Failed to push image to ACR"
    exit 1
}
Write-Host "✅ Image pushed to ACR successfully" -ForegroundColor Green

# Step 7: Get ACR Credentials
Write-Host "`n📝 Step 7: Retrieving ACR credentials..." -ForegroundColor Yellow
$acrCredentials = az acr credential show --name $AcrName | ConvertFrom-Json
$acrUsername = $acrCredentials.username
$acrPassword = $acrCredentials.passwords[0].value
Write-Host "✅ ACR credentials retrieved" -ForegroundColor Green

# Step 8: Deploy to Azure Container Apps
Write-Host "`n📝 Step 8: Deploying to Azure Container Apps..." -ForegroundColor Yellow

# Ensure we're in the solution root
Set-Location $solutionRoot

# Check if Bicep template exists
$bicepPath = Join-Path $solutionRoot "infra/main.bicep"
if (-not (Test-Path $bicepPath)) {
    Write-Error "Bicep template not found at $bicepPath"
    exit 1
}

Write-Host "   Using template: $bicepPath" -ForegroundColor Gray

az deployment group create `
    --resource-group $ResourceGroupName `
    --template-file $bicepPath `
    --parameters containerImage=$fullImageName `
    --parameters containerRegistry="${AcrName}.azurecr.io" `
    --parameters containerRegistryUsername=$acrUsername `
    --parameters containerRegistryPassword=$acrPassword `
    --output none

if ($LASTEXITCODE -ne 0) { 
    Write-Error "Failed to deploy Container App"
    exit 1
}
Write-Host "✅ Container App deployed successfully" -ForegroundColor Green

# Step 9: Get Application URL
Write-Host "`n📝 Step 9: Retrieving application URL..." -ForegroundColor Yellow
$fqdn = az containerapp show `
    --name eshoplite-store `
    --resource-group $ResourceGroupName `
    --query properties.configuration.ingress.fqdn `
    --output tsv

$appUrl = "https://$fqdn"

Write-Host "`n=============================================" -ForegroundColor Cyan
Write-Host "🎉 Deployment Complete!" -ForegroundColor Green
Write-Host "=============================================" -ForegroundColor Cyan
Write-Host "`n📍 Application URL: $appUrl" -ForegroundColor Cyan
Write-Host "`n📊 View logs:" -ForegroundColor Yellow
Write-Host "   az containerapp logs show --name eshoplite-store --resource-group $ResourceGroupName --follow" -ForegroundColor White
Write-Host "`n🔄 Update app:" -ForegroundColor Yellow
Write-Host "   docker build -t $fullImageName ." -ForegroundColor White
Write-Host "   docker push $fullImageName" -ForegroundColor White
Write-Host "   az containerapp update --name eshoplite-store --resource-group $ResourceGroupName --image $fullImageName" -ForegroundColor White
Write-Host "`n🧹 Cleanup:" -ForegroundColor Yellow
Write-Host "   az group delete --name $ResourceGroupName --yes" -ForegroundColor White
Write-Host ""
