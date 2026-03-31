# Azure Container Apps Deployment Guide

This guide provides step-by-step instructions for deploying the eShopLite.StoreFx application to Azure Container Apps.

## 📋 Prerequisites

- Azure subscription
- Azure CLI installed ([Download](https://docs.microsoft.com/cli/azure/install-azure-cli))
- Docker installed ([Download](https://docs.docker.com/get-docker/))
- .NET 10 SDK installed
- Git (for CI/CD setup)

## 🏗️ Architecture Overview

```
┌─────────────────────────────────────────────────────┐
│         Azure Container Apps Environment            │
│  ┌───────────────────────────────────────────────┐  │
│  │     eShopLite Container App                   │  │
│  │  ┌─────────────────────────────────────────┐  │  │
│  │  │  .NET 10 Blazor Server Application      │  │  │
│  │  │  - Auto-scaling (1-3 replicas)          │  │  │
│  │  │  - Health probes                        │  │  │
│  │  │  - HTTPS ingress                        │  │  │
│  │  └─────────────────────────────────────────┘  │  │
│  └───────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────┘
           │                            │
           ▼                            ▼
    ┌──────────────┐          ┌─────────────────┐
    │ Azure ACR    │          │  Application    │
    │ (Registry)   │          │  Insights       │
    └──────────────┘          └─────────────────┘
```

## 🚀 Quick Start Deployment

### Option 1: Manual Deployment

#### Step 1: Login to Azure
```bash
az login
az account set --subscription "YOUR_SUBSCRIPTION_ID"
```

#### Step 2: Create Resource Group
```bash
az group create \
  --name eshoplite-rg \
  --location eastus
```

#### Step 3: Create Azure Container Registry (ACR)
```bash
# Create ACR
az acr create \
  --resource-group eshoplite-rg \
  --name eshopliteacr \
  --sku Basic \
  --admin-enabled true

# Get ACR credentials
az acr credential show --name eshopliteacr
```

#### Step 4: Build and Push Docker Image
```bash
# Login to ACR
az acr login --name eshopliteacr

# Build and push image
docker build -t eshopliteacr.azurecr.io/eshoplite-store:latest .
docker push eshopliteacr.azurecr.io/eshoplite-store:latest
```

#### Step 5: Deploy to Azure Container Apps
```bash
# Update parameters file with your ACR name
# Edit infra/main.parameters.json

# Deploy infrastructure
az deployment group create \
  --resource-group eshoplite-rg \
  --template-file infra/main.bicep \
  --parameters @infra/main.parameters.json \
  --parameters containerRegistryUsername=<ACR_USERNAME> \
  --parameters containerRegistryPassword=<ACR_PASSWORD>
```

#### Step 6: Get Application URL
```bash
az containerapp show \
  --name eshoplite-store \
  --resource-group eshoplite-rg \
  --query properties.configuration.ingress.fqdn \
  --output tsv
```

### Option 2: Automated CI/CD with GitHub Actions

#### Step 1: Set up GitHub Secrets

In your GitHub repository, add the following secrets:

1. **AZURE_CREDENTIALS**: Service Principal JSON
   ```bash
   az ad sp create-for-rbac \
     --name "eshoplite-github-sp" \
     --role contributor \
     --scopes /subscriptions/{subscription-id}/resourceGroups/eshoplite-rg \
     --sdk-auth
   ```

2. **AZURE_SUBSCRIPTION_ID**: Your Azure subscription ID
3. **ACR_USERNAME**: ACR admin username
4. **ACR_PASSWORD**: ACR admin password

#### Step 2: Update Workflow Configuration

Edit `.github/workflows/deploy-container-apps.yml` and update:
- `AZURE_CONTAINER_REGISTRY`: Your ACR name
- `RESOURCE_GROUP`: Your resource group name

#### Step 3: Trigger Deployment

Push to the `main` branch or manually trigger the workflow from GitHub Actions tab.

## 🔧 Configuration

### Environment Variables

The container app is configured with the following environment variables:

- `ASPNETCORE_ENVIRONMENT`: Production
- `ASPNETCORE_URLS`: http://+:8080
- `APPLICATIONINSIGHTS_CONNECTION_STRING`: (Auto-configured)

### Scaling Configuration

Current scaling rules:
- **Min replicas**: 1
- **Max replicas**: 3
- **Trigger**: HTTP concurrent requests > 100

To modify scaling:
```bash
az containerapp update \
  --name eshoplite-store \
  --resource-group eshoplite-rg \
  --min-replicas 2 \
  --max-replicas 5
```

### Resource Allocation

- **CPU**: 0.5 cores per container
- **Memory**: 1 GB per container

## 📊 Monitoring

### View Application Logs
```bash
az containerapp logs show \
  --name eshoplite-store \
  --resource-group eshoplite-rg \
  --follow
```

### Access Application Insights

1. Navigate to Azure Portal
2. Find "eshoplite-env-appinsights" resource
3. View:
   - Application Map
   - Performance metrics
   - Failures and exceptions
   - Live metrics

### Log Analytics Queries

```kql
ContainerAppConsoleLogs_CL
| where ContainerAppName_s == "eshoplite-store"
| order by TimeGenerated desc
| limit 100
```

## 🧪 Testing Locally

### Build Docker Image
```bash
docker build -t eshoplite-store:local .
```

### Run Container Locally
```bash
docker run -p 8080:8080 \
  -e ASPNETCORE_ENVIRONMENT=Development \
  -e ASPNETCORE_URLS=http://+:8080 \
  eshoplite-store:local
```

Access the application at: http://localhost:8080

## 🔄 Update Deployment

### Deploy New Version
```bash
# Build and push new image
docker build -t eshopliteacr.azurecr.io/eshoplite-store:v2 .
docker push eshopliteacr.azurecr.io/eshoplite-store:v2

# Update container app
az containerapp update \
  --name eshoplite-store \
  --resource-group eshoplite-rg \
  --image eshopliteacr.azurecr.io/eshoplite-store:v2
```

### Rollback to Previous Revision
```bash
# List revisions
az containerapp revision list \
  --name eshoplite-store \
  --resource-group eshoplite-rg \
  --output table

# Activate specific revision
az containerapp revision activate \
  --revision <REVISION_NAME> \
  --resource-group eshoplite-rg
```

## 🛡️ Security Best Practices

1. **Use Managed Identity**: Update Bicep to use managed identity for ACR authentication
2. **Enable HTTPS Only**: Already configured in the template
3. **Restrict Ingress**: Set `externalIngress: false` for internal apps
4. **Regular Updates**: Keep base images and dependencies updated
5. **Secrets Management**: Use Azure Key Vault for sensitive configuration

## 💰 Cost Optimization

- **Auto-scaling**: Reduces costs during low traffic
- **Resource allocation**: Right-sized CPU/memory
- **Log retention**: Set to 30 days (adjustable)

Estimated monthly cost (1 replica running 24/7):
- Container Apps: ~$40-60/month
- Log Analytics: ~$10-20/month
- Application Insights: ~$0-10/month (free tier available)

## 🧹 Cleanup Resources

```bash
az group delete --name eshoplite-rg --yes --no-wait
```

## 📚 Additional Resources

- [Azure Container Apps Documentation](https://docs.microsoft.com/azure/container-apps/)
- [Bicep Documentation](https://docs.microsoft.com/azure/azure-resource-manager/bicep/)
- [.NET Container Images](https://hub.docker.com/_/microsoft-dotnet)
- [Application Insights for .NET](https://docs.microsoft.com/azure/azure-monitor/app/asp-net-core)

## 🐛 Troubleshooting

### Container fails to start
```bash
# Check container logs
az containerapp logs show \
  --name eshoplite-store \
  --resource-group eshoplite-rg \
  --tail 50

# Check revision status
az containerapp revision list \
  --name eshoplite-store \
  --resource-group eshoplite-rg
```

### Application not accessible
- Verify ingress is enabled and external
- Check NSG rules if using VNet integration
- Verify container is healthy in Azure Portal

### Database connection issues
- The app uses SQLite, which runs in-container
- For production, consider migrating to Azure SQL Database
- Ensure proper volume mounts if persistence is needed

## 📞 Support

For issues or questions:
- Azure Support: [Azure Support Portal](https://azure.microsoft.com/support/)
- GitHub Issues: Create an issue in this repository
