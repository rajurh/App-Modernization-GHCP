#!/bin/bash

# Azure Container Apps - Bash Deployment Script
#
# Usage:
#   Run this script from the solution root directory:
#   chmod +x scripts/deploy.sh
#   ./scripts/deploy.sh YOUR_SUBSCRIPTION_ID
#
# The script will automatically detect the solution root and locate required files.

set -e

# Default values
RESOURCE_GROUP="eshoplite-rg"
LOCATION="eastus"
ACR_NAME="eshopliteacr"
IMAGE_NAME="eshoplite-store"
IMAGE_TAG="latest"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Check if subscription ID is provided
if [ -z "$1" ]; then
    echo -e "${RED}Error: Subscription ID is required${NC}"
    echo "Usage: ./deploy.sh <SUBSCRIPTION_ID> [RESOURCE_GROUP] [LOCATION] [ACR_NAME]"
    exit 1
fi

SUBSCRIPTION_ID=$1
[ ! -z "$2" ] && RESOURCE_GROUP=$2
[ ! -z "$3" ] && LOCATION=$3
[ ! -z "$4" ] && ACR_NAME=$4

# Get script directory and solution root
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
SOLUTION_ROOT="$( cd "$SCRIPT_DIR/.." && pwd )"

echo -e "${CYAN}🚀 Starting Azure Container Apps Deployment${NC}"
echo -e "${CYAN}=============================================${NC}"
echo -e "${CYAN}Solution Root: $SOLUTION_ROOT${NC}"

# Change to solution root
cd "$SOLUTION_ROOT"

# Step 1: Login and set subscription
echo -e "\n${YELLOW}📝 Step 1: Setting up Azure subscription...${NC}"
az account set --subscription $SUBSCRIPTION_ID
echo -e "${GREEN}✅ Subscription set successfully${NC}"

# Step 2: Create Resource Group
echo -e "\n${YELLOW}📝 Step 2: Creating resource group...${NC}"
az group create --name $RESOURCE_GROUP --location $LOCATION --output none
echo -e "${GREEN}✅ Resource group '$RESOURCE_GROUP' created${NC}"

# Step 3: Create Azure Container Registry
echo -e "\n${YELLOW}📝 Step 3: Creating Azure Container Registry...${NC}"
az acr create \
    --resource-group $RESOURCE_GROUP \
    --name $ACR_NAME \
    --sku Basic \
    --admin-enabled true \
    --output none
echo -e "${GREEN}✅ ACR '$ACR_NAME' created successfully${NC}"

# Step 4: Login to ACR
echo -e "\n${YELLOW}📝 Step 4: Logging into ACR...${NC}"
az acr login --name $ACR_NAME
echo -e "${GREEN}✅ Logged into ACR successfully${NC}"

# Step 5: Build Docker Image
echo -e "\n${YELLOW}📝 Step 5: Building Docker image...${NC}"

# Check if Dockerfile exists
if [ ! -f "Dockerfile" ]; then
    echo -e "${RED}Error: Dockerfile not found in $SOLUTION_ROOT${NC}"
    exit 1
fi

FULL_IMAGE_NAME="$ACR_NAME.azurecr.io/$IMAGE_NAME:$IMAGE_TAG"
echo -e "   Current directory: $SOLUTION_ROOT"
echo -e "   Building image: $FULL_IMAGE_NAME"

docker build -t $FULL_IMAGE_NAME .
echo -e "${GREEN}✅ Docker image built: $FULL_IMAGE_NAME${NC}"

# Step 6: Push to ACR
echo -e "\n${YELLOW}📝 Step 6: Pushing image to ACR...${NC}"
docker push $FULL_IMAGE_NAME
echo -e "${GREEN}✅ Image pushed to ACR successfully${NC}"

# Step 7: Get ACR Credentials
echo -e "\n${YELLOW}📝 Step 7: Retrieving ACR credentials...${NC}"
ACR_USERNAME=$(az acr credential show --name $ACR_NAME --query username --output tsv)
ACR_PASSWORD=$(az acr credential show --name $ACR_NAME --query passwords[0].value --output tsv)
echo -e "${GREEN}✅ ACR credentials retrieved${NC}"

# Step 8: Deploy to Azure Container Apps
echo -e "\n${YELLOW}📝 Step 8: Deploying to Azure Container Apps...${NC}"

# Check if Bicep template exists
BICEP_PATH="$SOLUTION_ROOT/infra/main.bicep"
if [ ! -f "$BICEP_PATH" ]; then
    echo -e "${RED}Error: Bicep template not found at $BICEP_PATH${NC}"
    exit 1
fi

echo -e "   Using template: $BICEP_PATH"

az deployment group create \
    --resource-group $RESOURCE_GROUP \
    --template-file "$BICEP_PATH" \
    --parameters containerImage=$FULL_IMAGE_NAME \
    --parameters containerRegistry="$ACR_NAME.azurecr.io" \
    --parameters containerRegistryUsername=$ACR_USERNAME \
    --parameters containerRegistryPassword=$ACR_PASSWORD \
    --output none
echo -e "${GREEN}✅ Container App deployed successfully${NC}"

# Step 9: Get Application URL
echo -e "\n${YELLOW}📝 Step 9: Retrieving application URL...${NC}"
FQDN=$(az containerapp show \
    --name eshoplite-store \
    --resource-group $RESOURCE_GROUP \
    --query properties.configuration.ingress.fqdn \
    --output tsv)

APP_URL="https://$FQDN"

echo -e "\n${CYAN}=============================================${NC}"
echo -e "${GREEN}🎉 Deployment Complete!${NC}"
echo -e "${CYAN}=============================================${NC}"
echo -e "\n${CYAN}📍 Application URL: $APP_URL${NC}"
echo -e "\n${YELLOW}📊 View logs:${NC}"
echo -e "   az containerapp logs show --name eshoplite-store --resource-group $RESOURCE_GROUP --follow"
echo -e "\n${YELLOW}🔄 Update app:${NC}"
echo -e "   docker build -t $FULL_IMAGE_NAME ."
echo -e "   docker push $FULL_IMAGE_NAME"
echo -e "   az containerapp update --name eshoplite-store --resource-group $RESOURCE_GROUP --image $FULL_IMAGE_NAME"
echo -e "\n${YELLOW}🧹 Cleanup:${NC}"
echo -e "   az group delete --name $RESOURCE_GROUP --yes"
echo ""
