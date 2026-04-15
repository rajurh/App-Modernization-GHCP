# Azure App Service Deployment Guide - Quick Start

## 🚀 One-Command Deployment

The easiest way to deploy your Blazor application to Azure App Service is using the automated PowerShell script.

### Prerequisites

- **Azure Account** with active subscription
- **Azure CLI** - [Install here](https://docs.microsoft.com/cli/azure/install-azure-cli)
- **Docker Desktop** - [Install here](https://www.docker.com/products/docker-desktop) (must be running)
- **PowerShell** (Windows) or **PowerShell Core** (Mac/Linux)

### Quick Deploy - Interactive Mode

```powershell
# From the repository root, run:
.\deploy-to-appservice.ps1
```

The script will prompt you for:
- Web App Name (must be globally unique, e.g., `eshoplite-mycompany-2024`)
- Container Registry Name (alphanumeric only, e.g., `eshoplitemycompanyacr`)

### Quick Deploy - With Parameters

```powershell
# Full deployment with all parameters
.\deploy-to-appservice.ps1 `
    -ResourceGroupName "eshoplite-rg" `
    -Location "eastus" `
    -WebAppName "eshoplite-mycompany-app" `
    -ContainerRegistryName "eshoplitemycompanyacr" `
    -Sku "B1"
```

### Quick Deploy - With Optional Features

```powershell
# Deploy with Application Insights and GitHub Actions setup
.\deploy-to-appservice.ps1 `
    -ResourceGroupName "eshoplite-rg" `
    -WebAppName "eshoplite-mycompany-app" `
    -ContainerRegistryName "eshoplitemycompanyacr" `
    -EnableAppInsights `
    -ConfigureGitHubActions `
    -SetupFileShare
```

### Quick Deploy - From Command Prompt (Windows)

```cmd
REM Double-click deploy-to-appservice.bat or run:
deploy-to-appservice.bat
```

---

## 📋 Script Parameters Reference

| Parameter | Required | Default | Description |
|-----------|----------|---------|-------------|
| `ResourceGroupName` | No | `eshoplite-rg` | Azure Resource Group name |
| `Location` | No | `eastus` | Azure region (eastus, westus2, northeurope, etc.) |
| `WebAppName` | Prompted | - | Web App name (must be globally unique) |
| `ContainerRegistryName` | Prompted | - | ACR name (alphanumeric, globally unique) |
| `AppServicePlanName` | No | `{WebAppName}-plan` | App Service Plan name |
| `Sku` | No | `B1` | Pricing tier (F1, B1, B2, B3, S1, P1V2, etc.) |
| `SkipBuild` | No | false | Skip Docker build (use existing image) |
| `EnableAppInsights` | No | false | Enable Application Insights monitoring |
| `ConfigureGitHubActions` | No | false | Output GitHub Actions secrets |
| `SetupFileShare` | No | false | Create Azure File Share for SQLite |

---

## 🎯 Common Deployment Scenarios

### Scenario 1: First-Time Deployment

```powershell
# Interactive - will prompt for required values
.\deploy-to-appservice.ps1
```

### Scenario 2: Production Deployment with Monitoring

```powershell
.\deploy-to-appservice.ps1 `
    -ResourceGroupName "eshoplite-prod" `
    -WebAppName "eshoplite-prod-app" `
    -ContainerRegistryName "eshopliteprodacr" `
    -Sku "P1V2" `
    -EnableAppInsights `
    -SetupFileShare
```

### Scenario 3: Development Environment

```powershell
.\deploy-to-appservice.ps1 `
    -ResourceGroupName "eshoplite-dev" `
    -WebAppName "eshoplite-dev-app" `
    -ContainerRegistryName "eshoplitedevacr" `
    -Sku "B1"
```

### Scenario 4: Redeploy Without Rebuilding

```powershell
# Useful when only updating configuration
.\deploy-to-appservice.ps1 `
    -ResourceGroupName "eshoplite-rg" `
    -WebAppName "eshoplite-mycompany-app" `
    -ContainerRegistryName "eshoplitemycompanyacr" `
    -SkipBuild
```

### Scenario 5: Setup GitHub Actions CI/CD

```powershell
.\deploy-to-appservice.ps1 `
    -ResourceGroupName "eshoplite-rg" `
    -WebAppName "eshoplite-mycompany-app" `
    -ContainerRegistryName "eshoplitemycompanyacr" `
    -ConfigureGitHubActions
```

The script will output the secrets you need to add to GitHub.

---

## 🔧 What the Script Does

The deployment script automates the following steps:

1. ✅ **Prerequisites Check**
   - Verifies Azure CLI installation
   - Verifies Docker installation and status
   - Checks for Dockerfile existence

2. ✅ **Azure Login**
   - Verifies you're logged into Azure
   - Confirms the subscription to use

3. ✅ **Resource Creation**
   - Creates Resource Group (if doesn't exist)
   - Creates Azure Container Registry
   - Creates App Service Plan
   - Creates Web App

4. ✅ **Docker Operations**
   - Builds Docker image from Dockerfile
   - Tags image appropriately
   - Pushes to Azure Container Registry

5. ✅ **Web App Configuration**
   - Configures container settings
   - Sets environment variables
   - Enables container logging
   - Configures ACR credentials

6. ✅ **Optional Features**
   - Sets up Application Insights monitoring
   - Creates Azure File Share for database persistence
   - Generates GitHub Actions secrets

7. ✅ **Deployment Verification**
   - Restarts the Web App
   - Displays deployment summary with URLs
   - Optionally opens browser to app

---

## 📊 Pricing Tiers Comparison

| Tier | Code | Monthly Cost* | Recommended For |
|------|------|---------------|-----------------|
| Free | F1 | Free | Testing only (60 min/day limit) |
| Basic B1 | B1 | ~$13 | Development |
| Basic B2 | B2 | ~$26 | Small production apps |
| Standard S1 | S1 | ~$70 | Production with autoscaling |
| Premium P1V2 | P1V2 | ~$96 | High-performance production |

*Approximate pricing - check [Azure Pricing Calculator](https://azure.microsoft.com/pricing/calculator/) for accurate costs

---

## 🔍 Monitoring Your Deployment

### View Real-time Logs

```powershell
# Stream application logs
az webapp log tail `
    --name eshoplite-mycompany-app `
    --resource-group eshoplite-rg
```

### Download Logs

```powershell
# Download all logs to zip file
az webapp log download `
    --name eshoplite-mycompany-app `
    --resource-group eshoplite-rg `
    --log-file app-logs.zip
```

### Check Deployment Status

```powershell
# Get deployment status
az webapp show `
    --name eshoplite-mycompany-app `
    --resource-group eshoplite-rg `
    --query "{Name:name, State:state, URL:defaultHostName}"
```

### SSH into Container

```powershell
# Open SSH session to running container
az webapp ssh `
    --name eshoplite-mycompany-app `
    --resource-group eshoplite-rg
```

---

## 🛠️ Troubleshooting

### Issue: "Docker is not running"

**Solution:** Start Docker Desktop before running the script.

### Issue: "Web App Name already taken"

**Solution:** Web App names must be globally unique. Try adding a suffix:
```powershell
-WebAppName "eshoplite-yourcompany-2024"
```

### Issue: "Container Registry Name already taken"

**Solution:** ACR names must be globally unique and alphanumeric only:
```powershell
-ContainerRegistryName "eshopliteyourcompany2024acr"
```

### Issue: "Docker build failed"

**Solution:** Check Dockerfile exists and Docker daemon is running:
```powershell
docker ps  # Should list running containers
```

### Issue: Application shows "503 Service Unavailable"

**Solution:** Container is still starting. Wait 2-3 minutes, then check logs:
```powershell
az webapp log tail --name YourWebAppName --resource-group YourResourceGroup
```

### Issue: Database not persisting between restarts

**Solution:** Deploy with `-SetupFileShare` flag to create persistent storage:
```powershell
.\deploy-to-appservice.ps1 -SetupFileShare
```

Then update `appsettings.json`:
```json
{
  "ConnectionStrings": {
    "StoreDbContext": "Data Source=/app/data/eShopLite.db"
  }
}
```

---

## 🔄 Updating Your Deployment

### Update Application Code

```powershell
# Rebuild and redeploy
.\deploy-to-appservice.ps1 `
    -ResourceGroupName "eshoplite-rg" `
    -WebAppName "eshoplite-mycompany-app" `
    -ContainerRegistryName "eshoplitemycompanyacr"
```

### Update Configuration Only

```powershell
# Skip rebuild, just update settings
.\deploy-to-appservice.ps1 `
    -ResourceGroupName "eshoplite-rg" `
    -WebAppName "eshoplite-mycompany-app" `
    -ContainerRegistryName "eshoplitemycompanyacr" `
    -SkipBuild
```

### Scale Up (Change Pricing Tier)

```powershell
az appservice plan update `
    --name eshoplite-mycompany-app-plan `
    --resource-group eshoplite-rg `
    --sku P1V2
```

### Scale Out (Add Instances)

```powershell
az appservice plan update `
    --name eshoplite-mycompany-app-plan `
    --resource-group eshoplite-rg `
    --number-of-workers 3
```

---

## 🧹 Cleanup / Delete Resources

### Delete Entire Resource Group

```powershell
# WARNING: This deletes ALL resources in the group
az group delete --name eshoplite-rg --yes --no-wait
```

### Delete Individual Resources

```powershell
# Delete just the Web App
az webapp delete `
    --name eshoplite-mycompany-app `
    --resource-group eshoplite-rg

# Delete just the Container Registry
az acr delete `
    --name eshoplitemycompanyacr `
    --resource-group eshoplite-rg
```

---

## 🔐 Security Best Practices

1. **Enable HTTPS Only**
   ```powershell
   az webapp update `
       --name eshoplite-mycompany-app `
       --resource-group eshoplite-rg `
       --https-only true
   ```

2. **Use Managed Identity** (for future Azure service access)
   ```powershell
   az webapp identity assign `
       --name eshoplite-mycompany-app `
       --resource-group eshoplite-rg
   ```

3. **Restrict IP Access** (optional)
   ```powershell
   az webapp config access-restriction add `
       --name eshoplite-mycompany-app `
       --resource-group eshoplite-rg `
       --rule-name "Office IP" `
       --action Allow `
       --ip-address 203.0.113.0/24 `
       --priority 100
   ```

4. **Enable Diagnostic Logging**
   - Already enabled by deployment script
   - View in Azure Portal → App Service → Monitoring → Log stream

---

## 🚀 Next Steps After Deployment

- [ ] Configure custom domain name
- [ ] Enable Application Insights for monitoring
- [ ] Set up deployment slots for staging
- [ ] Configure autoscaling rules
- [ ] Implement Azure Key Vault for secrets
- [ ] Set up CI/CD with GitHub Actions
- [ ] Configure Azure Front Door or CDN
- [ ] Implement backup strategy for database

---

## 📚 Additional Resources

- [Azure App Service Documentation](https://docs.microsoft.com/azure/app-service/)
- [Azure Container Registry Documentation](https://docs.microsoft.com/azure/container-registry/)
- [Deploy Blazor to Azure](https://docs.microsoft.com/aspnet/core/blazor/host-and-deploy/server)
- [Azure CLI Reference](https://docs.microsoft.com/cli/azure/)
- [Docker Documentation](https://docs.docker.com/)

---

## 💬 Support

For issues with:
- **This script**: Check troubleshooting section above
- **Azure services**: Contact [Azure Support](https://azure.microsoft.com/support/)
- **Blazor framework**: See [ASP.NET Core documentation](https://docs.microsoft.com/aspnet/core/)

---

## 📄 Script Logs

The script provides detailed color-coded output:
- ✓ Green = Success
- ℹ Blue = Information
- ⚠ Yellow = Warning
- ✗ Red = Error

All Azure CLI operations are logged for troubleshooting.

---

**Happy Deploying! 🎉**
