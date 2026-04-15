<#
.SYNOPSIS
    Automated deployment script for eShopLite Blazor application to Azure App Service.

.DESCRIPTION
    This script automates the complete deployment process including:
    - Azure resource creation (Resource Group, Container Registry, App Service)
    - Docker image build and push to Azure Container Registry
    - Web App configuration and deployment
    - Optional: GitHub Actions setup and Application Insights

.PARAMETER ResourceGroupName
    Name of the Azure Resource Group (will be created if doesn't exist)

.PARAMETER Location
    Azure region for resources (default: eastus)

.PARAMETER WebAppName
    Name of the Azure Web App (must be globally unique)

.PARAMETER ContainerRegistryName
    Name of the Azure Container Registry (must be globally unique, alphanumeric only)

.PARAMETER AppServicePlanName
    Name of the App Service Plan (default: generated from WebAppName)

.PARAMETER Sku
    App Service Plan SKU (default: B1, options: F1, B1, B2, B3, S1, S2, S3, P1V2, P2V2, P3V2)

.PARAMETER SkipBuild
    Skip Docker image build (useful for redeployment)

.PARAMETER EnableAppInsights
    Enable Application Insights monitoring

.PARAMETER ConfigureGitHubActions
    Configure GitHub Actions secrets for CI/CD

.EXAMPLE
    .\deploy-to-appservice.ps1 -ResourceGroupName "eshoplite-rg" -WebAppName "eshoplite-app" -ContainerRegistryName "eshopliteacr"

.EXAMPLE
    .\deploy-to-appservice.ps1 -ResourceGroupName "eshoplite-rg" -WebAppName "eshoplite-app" -ContainerRegistryName "eshopliteacr" -EnableAppInsights -ConfigureGitHubActions

.EXAMPLE
    .\deploy-to-appservice.ps1 -ResourceGroupName "eshoplite-rg" -WebAppName "eshoplite-app" -ContainerRegistryName "eshopliteacr" -SkipBuild
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $false)]
    [string]$ResourceGroupName = "eshoplite-rg",

    [Parameter(Mandatory = $false)]
    [string]$Location = "australiaeast",

    [Parameter(Mandatory = $false)]
    [string]$WebAppName,

    [Parameter(Mandatory = $false)]
    [string]$ContainerRegistryName,

    [Parameter(Mandatory = $false)]
    [string]$AppServicePlanName,

    [Parameter(Mandatory = $false)]
    [ValidateSet("F1", "B1", "B2", "B3", "S1", "S2", "S3", "P1V2", "P2V2", "P3V2")]
    [string]$Sku = "F1",

    [Parameter(Mandatory = $false)]
    [switch]$SkipBuild,

    [Parameter(Mandatory = $false)]
    [switch]$EnableAppInsights,

    [Parameter(Mandatory = $false)]
    [switch]$ConfigureGitHubActions,

    [Parameter(Mandatory = $false)]
    [switch]$SetupFileShare
)

# Script configuration
$ErrorActionPreference = "Stop"
$ImageName = "eshoplite-blazor"
$ImageTag = "latest"

# Color-coded output functions
function Write-Success {
    param([string]$Message)
    Write-Host "✓ $Message" -ForegroundColor Green
}

function Write-Info {
    param([string]$Message)
    Write-Host "ℹ $Message" -ForegroundColor Cyan
}

function Write-Warning {
    param([string]$Message)
    Write-Host "⚠ $Message" -ForegroundColor Yellow
}

function Write-Error {
    param([string]$Message)
    Write-Host "✗ $Message" -ForegroundColor Red
}

function Write-Step {
    param([string]$Message)
    Write-Host "`n═══════════════════════════════════════════════════════" -ForegroundColor Blue
    Write-Host "  $Message" -ForegroundColor Blue
    Write-Host "═══════════════════════════════════════════════════════" -ForegroundColor Blue
}

# Check prerequisites
function Test-Prerequisites {
    Write-Step "Checking Prerequisites"
    
    $allGood = $true

    # Check Azure CLI
    try {
        $azVersion = az version --output json 2>$null | ConvertFrom-Json
        Write-Success "Azure CLI installed: $($azVersion.'azure-cli')"
    }
    catch {
        Write-Error "Azure CLI is not installed or not in PATH"
        Write-Info "Install from: https://docs.microsoft.com/cli/azure/install-azure-cli"
        $allGood = $false
    }

    # Check Docker
    if (-not $SkipBuild) {
        try {
            $dockerVersion = docker --version
            Write-Success "Docker installed: $dockerVersion"
            
            # Check if Docker is running
            docker ps > $null 2>&1
            if ($LASTEXITCODE -ne 0) {
                Write-Error "Docker is not running. Please start Docker Desktop."
                $allGood = $false
            }
        }
        catch {
            Write-Error "Docker is not installed or not in PATH"
            Write-Info "Install from: https://www.docker.com/products/docker-desktop"
            $allGood = $false
        }
    }

    # Check if Dockerfile exists
    if (-not $SkipBuild -and -not (Test-Path "Dockerfile")) {
        Write-Error "Dockerfile not found in current directory"
        $allGood = $false
    }

    if (-not $allGood) {
        throw "Prerequisites not met. Please install missing components."
    }

    Write-Success "All prerequisites met"
}

# Prompt for required parameters
function Get-DeploymentParameters {
    Write-Step "Gathering Deployment Parameters"

    # Web App Name
    if (-not $script:WebAppName) {
        $script:WebAppName = Read-Host "Enter Web App Name (must be globally unique)"
        if ([string]::IsNullOrWhiteSpace($script:WebAppName)) {
            throw "Web App Name is required"
        }
    }

    # Container Registry Name
    if (-not $script:ContainerRegistryName) {
        $script:ContainerRegistryName = Read-Host "Enter Container Registry Name (alphanumeric only, globally unique)"
        if ([string]::IsNullOrWhiteSpace($script:ContainerRegistryName)) {
            throw "Container Registry Name is required"
        }
        # Remove non-alphanumeric characters
        $script:ContainerRegistryName = $script:ContainerRegistryName -replace '[^a-zA-Z0-9]', ''
    }

    # App Service Plan Name
    if (-not $script:AppServicePlanName) {
        $script:AppServicePlanName = "$script:WebAppName-plan"
    }

    Write-Info "Resource Group: $ResourceGroupName"
    Write-Info "Location: $Location"
    Write-Info "Web App Name: $script:WebAppName"
    Write-Info "Container Registry: $script:ContainerRegistryName"
    Write-Info "App Service Plan: $script:AppServicePlanName"
    Write-Info "SKU: $Sku"
}

# Azure login check
function Confirm-AzureLogin {
    Write-Step "Verifying Azure Login"
    
    try {
        $account = az account show --output json 2>$null | ConvertFrom-Json
        Write-Success "Logged in as: $($account.user.name)"
        Write-Info "Subscription: $($account.name) ($($account.id))"
        
        $confirm = Read-Host "Continue with this subscription? (Y/n)"
        if ($confirm -eq 'n' -or $confirm -eq 'N') {
            Write-Info "Please login with: az login"
            az login
        }
    }
    catch {
        Write-Info "Not logged in. Initiating Azure login..."
        az login
    }
}

# Create or verify Resource Group
function New-AzureResourceGroup {
    Write-Step "Creating/Verifying Resource Group"
    
    $rgExists = az group exists --name $ResourceGroupName
    
    if ($rgExists -eq "true") {
        Write-Success "Resource Group '$ResourceGroupName' already exists"
    }
    else {
        Write-Info "Creating Resource Group '$ResourceGroupName' in '$Location'..."
        az group create --name $ResourceGroupName --location $Location --output none
        Write-Success "Resource Group created"
    }
}

# Create Azure Container Registry
function New-AzureContainerRegistry {
    Write-Step "Creating Azure Container Registry"
    
    # Check if ACR exists
    $acrExists = az acr show --name $ContainerRegistryName --resource-group $ResourceGroupName --output none 2>$null
    
    if ($LASTEXITCODE -eq 0) {
        Write-Success "Container Registry '$ContainerRegistryName' already exists"
    }
    else {
        Write-Info "Creating Container Registry '$ContainerRegistryName'..."
        az acr create `
            --resource-group $ResourceGroupName `
            --name $ContainerRegistryName `
            --sku Basic `
            --admin-enabled true `
            --output none
        
        Write-Success "Container Registry created"
    }
    
    # Get ACR credentials
    $script:AcrLoginServer = az acr show --name $ContainerRegistryName --query loginServer --output tsv
    Write-Info "ACR Login Server: $script:AcrLoginServer"
}

# Build and push Docker image
function Build-AndPushDockerImage {
    Write-Step "Building and Pushing Docker Image"
    
    # Login to ACR
    Write-Info "Logging in to Azure Container Registry..."
    az acr login --name $ContainerRegistryName
    
    # Build image
    $fullImageName = "$script:AcrLoginServer/${ImageName}:${ImageTag}"
    Write-Info "Building Docker image: $fullImageName"
    
    docker build -t $fullImageName .
    
    if ($LASTEXITCODE -ne 0) {
        throw "Docker build failed"
    }
    
    Write-Success "Docker image built successfully"
    
    # Push image
    Write-Info "Pushing image to Azure Container Registry..."
    docker push $fullImageName
    
    if ($LASTEXITCODE -ne 0) {
        throw "Docker push failed"
    }
    
    Write-Success "Image pushed to ACR: $fullImageName"
    
    return $fullImageName
}

# Create App Service Plan
function New-AzureAppServicePlan {
    Write-Step "Creating App Service Plan"
    
    $planExists = az appservice plan show --name $AppServicePlanName --resource-group $ResourceGroupName --output none 2>$null
    
    if ($LASTEXITCODE -eq 0) {
        Write-Success "App Service Plan '$AppServicePlanName' already exists"
    }
    else {
        Write-Info "Creating App Service Plan '$AppServicePlanName' with SKU '$Sku'..."
        az appservice plan create `
            --name $AppServicePlanName `
            --resource-group $ResourceGroupName `
            --is-linux `
            --sku $Sku `
            --output none
        
        Write-Success "App Service Plan created"
    }
}

# Create and configure Web App
function New-AzureWebApp {
    param([string]$ImageName)
    
    Write-Step "Creating and Configuring Web App"
    
    $webAppExists = az webapp show --name $WebAppName --resource-group $ResourceGroupName --output none 2>$null
    
    if ($LASTEXITCODE -eq 0) {
        Write-Success "Web App '$WebAppName' already exists"
    }
    else {
        Write-Info "Creating Web App '$WebAppName'..."
        # Create with placeholder image to avoid command line length issues
        az webapp create --resource-group $ResourceGroupName --plan $AppServicePlanName --name $WebAppName --deployment-container-image-name "mcr.microsoft.com/dotnet/samples:aspnetapp" --output none
        
        Write-Success "Web App created"
    }

    # Configure container settings
    Write-Info "Configuring container settings..."

    # Get ACR credentials
    $acrUsername = az acr credential show --name $ContainerRegistryName --query username --output tsv
    $acrPassword = az acr credential show --name $ContainerRegistryName --query "passwords[0].value" --output tsv

    # Set ACR credentials using updated flag names
    Write-Info "Setting container registry credentials..."
    az webapp config container set --name $WebAppName --resource-group $ResourceGroupName --container-registry-url "https://$script:AcrLoginServer" --container-registry-user $acrUsername --container-registry-password $acrPassword --output none

    # Set container image using az rest with a temporary file to avoid command length issues
    Write-Info "Setting container image via REST patch (using temp file)..."

    # Construct a compact image reference to avoid excessively long linuxFxVersion
    if ($ImageName -match '/') {
        # If ImageName looks like a full image path, extract last path segment and tag
        $lastSegment = $ImageName.Split('/')[-1]
        if ($lastSegment -match ':') {
            $repoName = $lastSegment.Split(':')[0]
            $tagName = $lastSegment.Split(':')[-1]
        }
        else {
            $repoName = $lastSegment
            $tagName = $ImageTag
        }
        $fullImageRef = "$script:AcrLoginServer/$repoName`:$tagName"
    }
    else {
        $fullImageRef = "$script:AcrLoginServer/$ImageName`:$ImageTag"
    }

    $linuxFx = "DOCKER|$fullImageRef"

    # Build REST URI (without query parameters)
    $subscriptionId = az account show --query id --output tsv
    $uri = "/subscriptions/$subscriptionId/resourceGroups/$ResourceGroupName/providers/Microsoft.Web/sites/$WebAppName"

    # Build JSON payload and write to temp file
    $payloadObj = @{ properties = @{ siteConfig = @{ linuxFxVersion = $linuxFx } } }
    $tmpFile = [System.IO.Path]::GetTempFileName()
    $payloadObj | ConvertTo-Json -Depth 5 | Out-File -FilePath $tmpFile -Encoding utf8

    # Use az rest with --uri-parameters for API version
    az rest --method PATCH --uri $uri --uri-parameters api-version=2021-02-01 --body "@$tmpFile" --output none

    # Remove temp file
    Remove-Item -Path $tmpFile -ErrorAction SilentlyContinue

    # Configure app settings (set individually to avoid command length issues)
    Write-Info "Configuring application settings..."
    az webapp config appsettings set --resource-group $ResourceGroupName --name $WebAppName --settings WEBSITES_PORT=8080 --output none

    az webapp config appsettings set --resource-group $ResourceGroupName --name $WebAppName --settings ASPNETCORE_ENVIRONMENT=Production --output none

    az webapp config appsettings set --resource-group $ResourceGroupName --name $WebAppName --settings ASPNETCORE_FORWARDEDHEADERS_ENABLED=true --output none

    # Enable container logging
    Write-Info "Enabling container logging..."
    az webapp log config --name $WebAppName --resource-group $ResourceGroupName --docker-container-logging filesystem --output none

    Write-Success "Web App configured"
}

# Setup Azure File Share for SQLite persistence
function New-AzureFileShare {
    Write-Step "Setting up Azure File Share for Database Persistence"
    
    $storageAccountName = $ContainerRegistryName.ToLower() + "storage"
    if ($storageAccountName.Length -gt 24) {
        $storageAccountName = $storageAccountName.Substring(0, 24)
    }
    
    Write-Info "Creating Storage Account '$storageAccountName'..."
    
    $storageExists = az storage account show --name $storageAccountName --resource-group $ResourceGroupName --output none 2>$null
    
    if ($LASTEXITCODE -ne 0) {
        az storage account create `
            --name $storageAccountName `
            --resource-group $ResourceGroupName `
            --sku Standard_LRS `
            --output none
    }
    
    # Get storage account key
    $storageKey = az storage account keys list `
        --resource-group $ResourceGroupName `
        --account-name $storageAccountName `
        --query "[0].value" `
        --output tsv
    
    # Create file share
    Write-Info "Creating File Share 'eshoplitedata'..."
    az storage share create `
        --name eshoplitedata `
        --account-name $storageAccountName `
        --account-key $storageKey `
        --output none 2>$null
    
    # Mount to Web App
    Write-Info "Mounting File Share to Web App..."
    az webapp config storage-account add `
        --resource-group $ResourceGroupName `
        --name $WebAppName `
        --custom-id eshoplitedb `
        --storage-type AzureFiles `
        --share-name eshoplitedata `
        --account-name $storageAccountName `
        --access-key $storageKey `
        --mount-path /app/data `
        --output none
    
    Write-Success "File Share configured for database persistence"
    Write-Warning "Update your appsettings.json to use: Data Source=/app/data/eShopLite.db"
}

# Enable Application Insights
function Enable-ApplicationInsights {
    Write-Step "Enabling Application Insights"
    
    $appInsightsName = "$WebAppName-insights"
    
    Write-Info "Creating Application Insights '$appInsightsName'..."
    
    $insights = az monitor app-insights component create `
        --app $appInsightsName `
        --location $Location `
        --resource-group $ResourceGroupName `
        --application-type web `
        --output json 2>$null | ConvertFrom-Json
    
    if ($LASTEXITCODE -eq 0) {
        $connectionString = $insights.connectionString
        
        Write-Info "Linking Application Insights to Web App..."
        az webapp config appsettings set `
            --resource-group $ResourceGroupName `
            --name $WebAppName `
            --settings APPLICATIONINSIGHTS_CONNECTION_STRING="$connectionString" `
            --output none
        
        Write-Success "Application Insights enabled"
    }
    else {
        Write-Warning "Failed to create Application Insights (may already exist or region not supported)"
    }
}

# Configure GitHub Actions secrets
function Set-GitHubActionsSecrets {
    Write-Step "Configuring GitHub Actions"
    
    Write-Info "Retrieving Azure credentials..."
    
    # Get ACR credentials
    $acrUsername = az acr credential show --name $ContainerRegistryName --query username --output tsv
    $acrPassword = az acr credential show --name $ContainerRegistryName --query "passwords[0].value" --output tsv
    
    # Get subscription ID
    $subscriptionId = az account show --query id --output tsv
    
    # Create service principal for GitHub Actions
    Write-Info "Creating Service Principal for GitHub Actions..."
    $sp = az ad sp create-for-rbac `
        --name "${WebAppName}-github-actions" `
        --role contributor `
        --scopes "/subscriptions/$subscriptionId/resourceGroups/$ResourceGroupName" `
        --sdk-auth 2>$null
    
    Write-Success "GitHub Secrets Configuration:"
    Write-Host ""
    Write-Host "Add these secrets to your GitHub repository (Settings → Secrets → Actions):" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "ACR_USERNAME:" -ForegroundColor Cyan
    Write-Host $acrUsername
    Write-Host ""
    Write-Host "ACR_PASSWORD:" -ForegroundColor Cyan
    Write-Host $acrPassword
    Write-Host ""
    Write-Host "AZURE_CREDENTIALS:" -ForegroundColor Cyan
    Write-Host $sp
    Write-Host ""
    Write-Host "Update .github/workflows/appservice-deploy.yml:" -ForegroundColor Yellow
    Write-Host "  AZURE_WEBAPP_NAME: '$WebAppName'" -ForegroundColor Cyan
    Write-Host "  RESOURCE_GROUP: '$ResourceGroupName'" -ForegroundColor Cyan
    Write-Host "  CONTAINER_REGISTRY: '$script:AcrLoginServer'" -ForegroundColor Cyan
    Write-Host ""
}

# Restart Web App
function Restart-AzureWebApp {
    Write-Step "Restarting Web App"
    
    Write-Info "Restarting '$WebAppName'..."
    az webapp restart --name $WebAppName --resource-group $ResourceGroupName --output none
    Write-Success "Web App restarted"
}

# Display deployment summary
function Show-DeploymentSummary {
    Write-Step "Deployment Complete!"
    
    $url = az webapp show --name $WebAppName --resource-group $ResourceGroupName --query defaultHostName --output tsv
    
    Write-Host ""
    Write-Success "Your Blazor application has been deployed successfully!"
    Write-Host ""
    Write-Host "═══════════════════════════════════════════════════════" -ForegroundColor Green
    Write-Host "  DEPLOYMENT SUMMARY" -ForegroundColor Green
    Write-Host "═══════════════════════════════════════════════════════" -ForegroundColor Green
    Write-Host ""
    Write-Host "Application URL:      " -NoNewline
    Write-Host "https://$url" -ForegroundColor Cyan
    Write-Host "Resource Group:       " -NoNewline
    Write-Host "$ResourceGroupName" -ForegroundColor Cyan
    Write-Host "Web App Name:         " -NoNewline
    Write-Host "$WebAppName" -ForegroundColor Cyan
    Write-Host "Container Registry:   " -NoNewline
    Write-Host "$script:AcrLoginServer" -ForegroundColor Cyan
    Write-Host "App Service Plan:     " -NoNewline
    Write-Host "$AppServicePlanName ($Sku)" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "═══════════════════════════════════════════════════════" -ForegroundColor Green
    Write-Host ""
    Write-Host "Useful Commands:" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "  View logs:" -ForegroundColor Cyan
    Write-Host "    az webapp log tail --name $WebAppName --resource-group $ResourceGroupName" -ForegroundColor Gray
    Write-Host ""
    Write-Host "  Open in browser:" -ForegroundColor Cyan
    Write-Host "    start https://$url" -ForegroundColor Gray
    Write-Host ""
    Write-Host "  SSH into container:" -ForegroundColor Cyan
    Write-Host "    az webapp ssh --name $WebAppName --resource-group $ResourceGroupName" -ForegroundColor Gray
    Write-Host ""
    
    if ($SetupFileShare) {
        Write-Warning "Remember to update appsettings.json connection string to: Data Source=/app/data/eShopLite.db"
    }
}

# Main execution
try {
    Write-Host ""
    Write-Host "╔═══════════════════════════════════════════════════════════════╗" -ForegroundColor Magenta
    Write-Host "║                                                               ║" -ForegroundColor Magenta
    Write-Host "║     Azure App Service Deployment for Blazor Application      ║" -ForegroundColor Magenta
    Write-Host "║                                                               ║" -ForegroundColor Magenta
    Write-Host "╚═══════════════════════════════════════════════════════════════╝" -ForegroundColor Magenta
    Write-Host ""
    
    # Run deployment steps
    Test-Prerequisites
    Get-DeploymentParameters
    Confirm-AzureLogin
    New-AzureResourceGroup
    New-AzureContainerRegistry
    
    if (-not $SkipBuild) {
        $imageName = Build-AndPushDockerImage
    }
    else {
        $imageName = "$script:AcrLoginServer/${ImageName}:${ImageTag}"
        Write-Info "Skipping build, using existing image: $imageName"
    }
    
    New-AzureAppServicePlan
    New-AzureWebApp -ImageName $imageName
    
    if ($SetupFileShare) {
        New-AzureFileShare
    }
    
    if ($EnableAppInsights) {
        Enable-ApplicationInsights
    }
    
    if ($ConfigureGitHubActions) {
        Set-GitHubActionsSecrets
    }
    
    Restart-AzureWebApp
    Show-DeploymentSummary

    # Get and display the final URL prominently
    $finalUrl = az webapp show --name $WebAppName --resource-group $ResourceGroupName --query defaultHostName --output tsv

    Write-Host ""
    Write-Host "╔═══════════════════════════════════════════════════════════════╗" -ForegroundColor Green
    Write-Host "║                                                               ║" -ForegroundColor Green
    Write-Host "║                   🚀 DEPLOYMENT SUCCESSFUL! 🚀                ║" -ForegroundColor Green
    Write-Host "║                                                               ║" -ForegroundColor Green
    Write-Host "╚═══════════════════════════════════════════════════════════════╝" -ForegroundColor Green
    Write-Host ""
    Write-Host "Your application is now live at:" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "    https://$finalUrl" -ForegroundColor Cyan -BackgroundColor DarkBlue
    Write-Host ""

    # Open browser
    $openBrowser = Read-Host "Open application in browser? (Y/n)"
    if ($openBrowser -ne 'n' -and $openBrowser -ne 'N') {
        Start-Process "https://$finalUrl"
    }

    Write-Host ""
    Write-Success "Deployment script completed successfully!"
    Write-Host ""
}
catch {
    Write-Host ""
    Write-Error "Deployment failed: $_"
    Write-Host ""
    Write-Host "Stack Trace:" -ForegroundColor Red
    Write-Host $_.ScriptStackTrace -ForegroundColor Gray
    exit 1
}
