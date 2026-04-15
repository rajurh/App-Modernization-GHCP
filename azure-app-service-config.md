# Azure App Service Deployment Guide for eShopLite Blazor App

## Prerequisites

1. **Azure Account** with an active subscription
2. **Azure CLI** installed locally
3. **GitHub repository** with your code
4. **Azure Container Registry** (ACR) or use Azure managed registry

## Step 1: Create Azure Resources

### Option A: Using Azure CLI (Recommended)

```bash
# Set variables
RESOURCE_GROUP="eshoplite-rg"
LOCATION="eastus"
APP_SERVICE_PLAN="eshoplite-plan"
WEBAPP_NAME="eshoplite-blazor-app"  # Must be globally unique
ACR_NAME="eshopliteacr"  # Must be globally unique, alphanumeric only

# Login to Azure
az login

# Create Resource Group
az group create --name $RESOURCE_GROUP --location $LOCATION

# Create Azure Container Registry
az acr create \
  --resource-group $RESOURCE_GROUP \
  --name $ACR_NAME \
  --sku Basic \
  --admin-enabled true

# Create App Service Plan (Linux)
az appservice plan create \
  --name $APP_SERVICE_PLAN \
  --resource-group $RESOURCE_GROUP \
  --is-linux \
  --sku B1

# Create Web App with Container
az webapp create \
  --resource-group $RESOURCE_GROUP \
  --plan $APP_SERVICE_PLAN \
  --name $WEBAPP_NAME \
  --deployment-container-image-name mcr.microsoft.com/dotnet/samples:aspnetapp

# Configure Web App for your container
az webapp config appsettings set \
  --resource-group $RESOURCE_GROUP \
  --name $WEBAPP_NAME \
  --settings WEBSITES_PORT=8080

# Enable Container Logging
az webapp log config \
  --name $WEBAPP_NAME \
  --resource-group $RESOURCE_GROUP \
  --docker-container-logging filesystem
```

### Option B: Using Azure Portal

1. Navigate to [Azure Portal](https://portal.azure.com)
2. Create a **Resource Group**
3. Create an **Azure Container Registry** (Basic SKU)
   - Enable Admin user in Access keys
4. Create a **Web App**:
   - Publish: **Docker Container**
   - Operating System: **Linux**
   - Region: Choose your preferred region
   - Pricing Plan: **B1** (Basic) or higher
   - Container settings:
     - Image Source: Azure Container Registry
     - Registry: Select your ACR
     - Image: Will be set by GitHub Actions

## Step 2: Configure GitHub Secrets

Add these secrets to your GitHub repository (Settings → Secrets and variables → Actions):

### Required Secrets:

1. **ACR_USERNAME**
   ```bash
   az acr credential show --name $ACR_NAME --query username --output tsv
   ```

2. **ACR_PASSWORD**
   ```bash
   az acr credential show --name $ACR_NAME --query "passwords[0].value" --output tsv
   ```

3. **AZURE_CREDENTIALS**
   ```bash
   az ad sp create-for-rbac \
     --name "eshoplite-github-actions" \
     --role contributor \
     --scopes /subscriptions/{subscription-id}/resourceGroups/$RESOURCE_GROUP \
     --sdk-auth
   ```
   Copy the entire JSON output

## Step 3: Update GitHub Workflow Variables

Edit `.github/workflows/appservice-container-deploy.yml` and update:

```yaml
env:
  AZURE_WEBAPP_NAME: 'your-actual-webapp-name'
  RESOURCE_GROUP: 'your-actual-resource-group'
  CONTAINER_REGISTRY: 'yourregistry.azurecr.io'  # e.g., eshopliteacr.azurecr.io
  IMAGE_NAME: 'eshoplite-blazor'
```

## Step 4: Deploy

1. **Commit and push** your changes to the `main` branch
2. GitHub Actions will automatically:
   - Build your Docker image
   - Push to Azure Container Registry
   - Deploy to Azure App Service
3. Monitor deployment in **GitHub Actions** tab

## Step 5: Verify Deployment

```bash
# Get Web App URL
az webapp show \
  --name $WEBAPP_NAME \
  --resource-group $RESOURCE_GROUP \
  --query defaultHostName --output tsv

# Open in browser
echo "https://$(az webapp show --name $WEBAPP_NAME --resource-group $RESOURCE_GROUP --query defaultHostName --output tsv)"

# View logs
az webapp log tail \
  --name $WEBAPP_NAME \
  --resource-group $RESOURCE_GROUP
```

## Configuration Notes

### SQLite Database Persistence

Your app uses SQLite (`eShopLite.db`). For production:

**Option 1: Azure File Share (Recommended)**
```bash
# Create Storage Account
STORAGE_ACCOUNT="eshoplitestorage"
az storage account create \
  --name $STORAGE_ACCOUNT \
  --resource-group $RESOURCE_GROUP \
  --sku Standard_LRS

# Create File Share
az storage share create \
  --name eshoplitedata \
  --account-name $STORAGE_ACCOUNT

# Mount to App Service
az webapp config storage-account add \
  --resource-group $RESOURCE_GROUP \
  --name $WEBAPP_NAME \
  --custom-id eshoplitedb \
  --storage-type AzureFiles \
  --share-name eshoplitedata \
  --account-name $STORAGE_ACCOUNT \
  --mount-path /app/data \
  --access-key $(az storage account keys list --resource-group $RESOURCE_GROUP --account-name $STORAGE_ACCOUNT --query '[0].value' -o tsv)
```

Update `appsettings.json`:
```json
{
  "ConnectionStrings": {
    "StoreDbContext": "Data Source=/app/data/eShopLite.db"
  }
}
```

**Option 2: Azure SQL Database** (Future migration)
- Consider migrating to Azure SQL Database for better scalability

### Environment-Specific Settings

Add application settings in Azure Portal or via CLI:
```bash
az webapp config appsettings set \
  --resource-group $RESOURCE_GROUP \
  --name $WEBAPP_NAME \
  --settings \
    ASPNETCORE_ENVIRONMENT=Production \
    WEBSITES_PORT=8080 \
    ASPNETCORE_FORWARDEDHEADERS_ENABLED=true
```

### Custom Domain & SSL

```bash
# Add custom domain
az webapp config hostname add \
  --webapp-name $WEBAPP_NAME \
  --resource-group $RESOURCE_GROUP \
  --hostname www.yourdomain.com

# Bind SSL certificate (App Service Managed Certificate - Free)
az webapp config ssl create \
  --resource-group $RESOURCE_GROUP \
  --name $WEBAPP_NAME \
  --hostname www.yourdomain.com
```

## Scaling Options

### Vertical Scaling (Scale Up)
```bash
# Upgrade to P1V2 (Production tier)
az appservice plan update \
  --name $APP_SERVICE_PLAN \
  --resource-group $RESOURCE_GROUP \
  --sku P1V2
```

### Horizontal Scaling (Scale Out)
```bash
# Scale to 3 instances
az appservice plan update \
  --name $APP_SERVICE_PLAN \
  --resource-group $RESOURCE_GROUP \
  --number-of-workers 3
```

## Monitoring & Diagnostics

### Enable Application Insights
```bash
az monitor app-insights component create \
  --app eshoplite-insights \
  --location $LOCATION \
  --resource-group $RESOURCE_GROUP \
  --application-type web

# Link to Web App
INSTRUMENTATION_KEY=$(az monitor app-insights component show \
  --app eshoplite-insights \
  --resource-group $RESOURCE_GROUP \
  --query instrumentationKey -o tsv)

az webapp config appsettings set \
  --resource-group $RESOURCE_GROUP \
  --name $WEBAPP_NAME \
  --settings APPLICATIONINSIGHTS_CONNECTION_STRING="InstrumentationKey=$INSTRUMENTATION_KEY"
```

### View Logs
```bash
# Stream logs
az webapp log tail --name $WEBAPP_NAME --resource-group $RESOURCE_GROUP

# Download logs
az webapp log download --name $WEBAPP_NAME --resource-group $RESOURCE_GROUP
```

## Troubleshooting

### Container fails to start
```bash
# Check container logs
az webapp log tail --name $WEBAPP_NAME --resource-group $RESOURCE_GROUP

# Verify image is accessible
az acr repository show --name $ACR_NAME --image $IMAGE_NAME:latest
```

### Port binding issues
- Ensure `WEBSITES_PORT=8080` matches the Dockerfile `EXPOSE 8080`
- Verify `ASPNETCORE_URLS=http://+:8080` in Dockerfile

### Database not persisting
- Implement Azure File Share mounting (see SQLite section above)
- Container restarts will lose data without persistent storage

## Cost Optimization

- **Development**: Use B1 Basic tier (~$13/month)
- **Production**: Use P1V2 Premium tier (~$96/month) for better performance
- **Free Tier**: F1 available but limited (no custom domains, 60 min/day)

## Security Best Practices

1. **Use Managed Identity** (future enhancement)
2. **Enable HTTPS Only**:
   ```bash
   az webapp update --name $WEBAPP_NAME --resource-group $RESOURCE_GROUP --https-only true
   ```
3. **Restrict access** with VNet integration or IP restrictions
4. **Regular updates**: Keep base images and packages updated

## Next Steps

After successful deployment:
1. ✅ Configure custom domain
2. ✅ Set up Application Insights monitoring
3. ✅ Implement persistent storage for SQLite
4. ✅ Configure auto-scaling rules
5. ✅ Set up staging slots for zero-downtime deployments
6. 🔄 Consider future migration to Azure SQL Database
7. 🔄 Implement Azure Key Vault for secrets management

## Resources

- [Azure App Service Documentation](https://docs.microsoft.com/azure/app-service/)
- [Azure Container Registry Documentation](https://docs.microsoft.com/azure/container-registry/)
- [Blazor on Azure](https://docs.microsoft.com/aspnet/core/blazor/host-and-deploy/server)
