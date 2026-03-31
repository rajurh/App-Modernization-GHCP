# Quick Start - Azure Container Apps Deployment

Deploy eShopLite to Azure Container Apps in minutes!

## 🚀 Prerequisites

- Azure CLI installed
- Docker installed  
- Azure subscription

## 🔍 Pre-Flight Check (Recommended)

Before deploying, validate your environment:

```powershell
# Run validation script
.\scripts\validate.ps1
```

This will check:
- ✅ All required files exist
- ✅ Docker is running
- ✅ Azure CLI is installed
- ✅ You're in the correct directory

## ⚡ 5-Minute Deployment

### 1️⃣ Login and Setup
```bash
# Login to Azure
az login

# Set subscription
az account set --subscription "YOUR_SUBSCRIPTION_ID"

# Create resource group
az group create --name eshoplite-rg --location eastus
```

### 2️⃣ Create Container Registry
```bash
# Create ACR
az acr create --resource-group eshoplite-rg --name eshopliteacr --sku Basic --admin-enabled true

# Login to ACR
az acr login --name eshopliteacr
```

### 3️⃣ Build and Push Image
```bash
# Build Docker image
docker build -t eshopliteacr.azurecr.io/eshoplite-store:latest .

# Push to ACR
docker push eshopliteacr.azurecr.io/eshoplite-store:latest
```

### 4️⃣ Get ACR Credentials
```bash
az acr credential show --name eshopliteacr
# Copy the username and password
```

### 5️⃣ Deploy to Azure Container Apps

**Update** `infra/main.parameters.json`:
```json
{
  "containerImage": {
    "value": "eshopliteacr.azurecr.io/eshoplite-store:latest"
  },
  "containerRegistry": {
    "value": "eshopliteacr.azurecr.io"
  }
}
```

**Deploy:**
```bash
az deployment group create \
  --resource-group eshoplite-rg \
  --template-file infra/main.bicep \
  --parameters @infra/main.parameters.json \
  --parameters containerRegistryUsername=<FROM_STEP_4> \
  --parameters containerRegistryPassword=<FROM_STEP_4>
```

### 6️⃣ Get Your App URL
```bash
az containerapp show \
  --name eshoplite-store \
  --resource-group eshoplite-rg \
  --query properties.configuration.ingress.fqdn \
  --output tsv
```

## ✅ Verify Deployment

Open the URL from step 6 in your browser - your app is live! 🎉

## 🔄 Update Your App

```bash
# Build new version
docker build -t eshopliteacr.azurecr.io/eshoplite-store:v2 .

# Push to ACR
docker push eshopliteacr.azurecr.io/eshoplite-store:v2

# Update Container App
az containerapp update \
  --name eshoplite-store \
  --resource-group eshoplite-rg \
  --image eshopliteacr.azurecr.io/eshoplite-store:v2
```

## 📊 Monitor Your App

```bash
# View live logs
az containerapp logs show \
  --name eshoplite-store \
  --resource-group eshoplite-rg \
  --follow
```

## 🧹 Cleanup

```bash
az group delete --name eshoplite-rg --yes
```

## 🆘 Need Help?

See the full [Deployment Guide](DEPLOYMENT.md) for detailed instructions, troubleshooting, and advanced configuration.
