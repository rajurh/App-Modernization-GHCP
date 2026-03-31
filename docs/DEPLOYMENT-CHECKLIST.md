# Azure Container Apps - Deployment Checklist

Use this checklist to ensure a smooth deployment of eShopLite to Azure Container Apps.

## ✅ Pre-Deployment Checklist

### Prerequisites
- [ ] Azure CLI installed and updated (`az --version`)
- [ ] Docker Desktop installed and running
- [ ] .NET 10 SDK installed
- [ ] Valid Azure subscription with appropriate permissions
- [ ] Git installed (for CI/CD)

### Azure Setup
- [ ] Azure subscription ID obtained
- [ ] Resource group name decided (default: `eshoplite-rg`)
- [ ] Azure region selected (default: `eastus`)
- [ ] ACR name decided and available (default: `eshopliteacr`)

### Files Review
- [ ] `Dockerfile` reviewed and customized if needed
- [ ] `infra/main.bicep` parameters reviewed
- [ ] `infra/main.parameters.json` updated with your values
- [ ] Connection strings and secrets identified

## 🚀 Deployment Steps

### Option A: Automated Script Deployment

#### PowerShell (Windows)
- [ ] Open PowerShell as Administrator
- [ ] Navigate to project root directory
- [ ] Run: `.\scripts\deploy.ps1 -SubscriptionId "YOUR_SUB_ID"`
- [ ] Wait for deployment completion (10-15 minutes)
- [ ] Copy the application URL from output
- [ ] Test application in browser

#### Bash (Linux/Mac)
- [ ] Open terminal
- [ ] Navigate to project root directory
- [ ] Make script executable: `chmod +x scripts/deploy.sh`
- [ ] Run: `./scripts/deploy.sh YOUR_SUB_ID`
- [ ] Wait for deployment completion (10-15 minutes)
- [ ] Copy the application URL from output
- [ ] Test application in browser

### Option B: Manual Step-by-Step Deployment

1. **Azure Login**
   - [ ] `az login`
   - [ ] `az account set --subscription "YOUR_SUB_ID"`
   - [ ] `az account show` (verify subscription)

2. **Resource Group**
   - [ ] `az group create --name eshoplite-rg --location eastus`
   - [ ] Verify in Azure Portal

3. **Container Registry**
   - [ ] `az acr create --resource-group eshoplite-rg --name eshopliteacr --sku Basic --admin-enabled true`
   - [ ] `az acr login --name eshopliteacr`
   - [ ] Verify ACR in Azure Portal

4. **Build & Push Image**
   - [ ] `docker build -t eshopliteacr.azurecr.io/eshoplite-store:latest .`
   - [ ] Build completed successfully
   - [ ] `docker push eshopliteacr.azurecr.io/eshoplite-store:latest`
   - [ ] Push completed successfully
   - [ ] Verify image in ACR (Azure Portal or `az acr repository list`)

5. **Get ACR Credentials**
   - [ ] `az acr credential show --name eshopliteacr`
   - [ ] Copy username
   - [ ] Copy password

6. **Update Parameters**
   - [ ] Edit `infra/main.parameters.json`
   - [ ] Update `containerImage` value
   - [ ] Update `containerRegistry` value
   - [ ] Save file

7. **Deploy Infrastructure**
   ```bash
   az deployment group create \
     --resource-group eshoplite-rg \
     --template-file infra/main.bicep \
     --parameters @infra/main.parameters.json \
     --parameters containerRegistryUsername=<USERNAME> \
     --parameters containerRegistryPassword=<PASSWORD>
   ```
   - [ ] Deployment started
   - [ ] Wait for completion (5-10 minutes)
   - [ ] Deployment succeeded

8. **Get Application URL**
   - [ ] Run: `az containerapp show --name eshoplite-store --resource-group eshoplite-rg --query properties.configuration.ingress.fqdn --output tsv`
   - [ ] Copy FQDN
   - [ ] Open `https://<FQDN>` in browser

### Option C: GitHub Actions CI/CD

1. **Fork Repository**
   - [ ] Fork repository to your GitHub account
   - [ ] Clone to local machine

2. **Create Service Principal**
   ```bash
   az ad sp create-for-rbac \
     --name "eshoplite-github-sp" \
     --role contributor \
     --scopes /subscriptions/{subscription-id}/resourceGroups/eshoplite-rg \
     --sdk-auth
   ```
   - [ ] Copy JSON output

3. **Configure GitHub Secrets**
   - [ ] Go to repository Settings → Secrets and variables → Actions
   - [ ] Add `AZURE_CREDENTIALS` (JSON from step 2)
   - [ ] Add `AZURE_SUBSCRIPTION_ID`
   - [ ] Add `ACR_USERNAME`
   - [ ] Add `ACR_PASSWORD`

4. **Update Workflow**
   - [ ] Edit `.github/workflows/deploy-container-apps.yml`
   - [ ] Update `AZURE_CONTAINER_REGISTRY` value
   - [ ] Update `RESOURCE_GROUP` if changed
   - [ ] Commit and push changes

5. **Trigger Deployment**
   - [ ] Push to `main` branch OR
   - [ ] Manually trigger from Actions tab
   - [ ] Monitor workflow execution
   - [ ] Check for successful deployment

## ✅ Post-Deployment Verification

### Functional Testing
- [ ] Application URL accessible via HTTPS
- [ ] Home page loads correctly
- [ ] No console errors in browser DevTools
- [ ] Application features work as expected
- [ ] Blazor SignalR connection established

### Health Checks
- [ ] Container app status is "Running" in Portal
- [ ] Health probes are passing (green checkmarks)
- [ ] No error logs in container logs
- [ ] Metrics showing in Application Insights

### Monitoring Setup
- [ ] Application Insights telemetry flowing
- [ ] Log Analytics workspace receiving logs
- [ ] Alerts configured (optional)
- [ ] Dashboard created (optional)

### Performance Testing
- [ ] Page load time acceptable (<3 seconds)
- [ ] Auto-scaling working (test with load)
- [ ] CPU/Memory usage within limits
- [ ] No memory leaks observed

## 🔧 Configuration Validation

- [ ] Environment variables correct
- [ ] Connection strings work
- [ ] HTTPS enforced
- [ ] Ingress publicly accessible (or restricted as needed)
- [ ] Secrets properly stored
- [ ] Managed identity configured (if applicable)

## 📊 Monitoring & Logging

- [ ] Can view live logs: `az containerapp logs show --name eshoplite-store --resource-group eshoplite-rg --follow`
- [ ] Application Insights dashboard accessible
- [ ] Log Analytics queries working
- [ ] Application Map showing dependencies

## 🔄 Operations Validation

### Update Deployment
- [ ] Test updating to new image version
- [ ] Verify zero-downtime deployment
- [ ] Test rollback to previous revision

### Scaling
- [ ] Manual scale test: `az containerapp update --min-replicas 2 --max-replicas 5`
- [ ] Auto-scale triggered under load
- [ ] Scale-down working during low traffic

## 🛡️ Security Review

- [ ] HTTPS-only access enforced
- [ ] ACR credentials stored as secrets
- [ ] No secrets in code or config files
- [ ] Network security group configured (if needed)
- [ ] Managed identity used where possible
- [ ] RBAC permissions reviewed

## 💰 Cost Management

- [ ] Review estimated costs in Azure Portal
- [ ] Set up budget alerts
- [ ] Configure auto-scaling for cost optimization
- [ ] Monitor daily costs

## 📝 Documentation

- [ ] Update README with deployment URL
- [ ] Document any configuration changes
- [ ] Share access with team members
- [ ] Create runbook for operations

## 🧹 Cleanup (Testing Only)

If this was a test deployment:
- [ ] Stop container app
- [ ] Delete resource group: `az group delete --name eshoplite-rg --yes`
- [ ] Verify resources deleted in Portal
- [ ] Remove GitHub secrets (if applicable)

## 🚨 Troubleshooting

If issues arise, check:
- [ ] Container logs for errors
- [ ] Application Insights for exceptions
- [ ] Network connectivity
- [ ] ACR image availability
- [ ] Resource quotas not exceeded
- [ ] Review [DEPLOYMENT.md](docs/DEPLOYMENT.md#-troubleshooting)

## 📞 Support Contacts

- **Azure Support**: https://azure.microsoft.com/support/
- **GitHub Issues**: [Create Issue]
- **Documentation**: https://docs.microsoft.com/azure/container-apps/

---

## 🎉 Success Criteria

Your deployment is successful when:
- ✅ Application accessible via HTTPS
- ✅ All health checks passing
- ✅ Monitoring data flowing
- ✅ No critical errors in logs
- ✅ Auto-scaling working
- ✅ Team can access and operate

---

**Deployment Date**: _________________  
**Deployed By**: _________________  
**Environment**: _________________  
**Application URL**: _________________  

**Notes**:
