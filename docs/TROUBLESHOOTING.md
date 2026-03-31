# Common Deployment Issues & Solutions

## Issue 1: "Dockerfile not found" Error

### Error Message
```
ERROR: failed to build: failed to solve: failed to read dockerfile: open Dockerfile: no such file or directory
```

### Cause
The deployment script cannot find the `Dockerfile` in the expected location.

### Solutions

#### Solution 1: Run from Correct Directory
The script must be run from the **solution root directory**, not from the `scripts` folder.

**Correct:**
```powershell
# From solution root (where Dockerfile is located)
.\scripts\deploy.ps1 -SubscriptionId "YOUR_SUB_ID"
```

**Incorrect:**
```powershell
# From scripts directory - DON'T DO THIS
cd scripts
.\deploy.ps1 -SubscriptionId "YOUR_SUB_ID"
```

#### Solution 2: Verify Dockerfile Exists
Check that the Dockerfile exists in the solution root:

**PowerShell:**
```powershell
Test-Path .\Dockerfile
# Should return: True
```

**Bash:**
```bash
ls -la Dockerfile
# Should show the file
```

#### Solution 3: Check File Location
Ensure your directory structure looks like this:
```
solution-root/
├── Dockerfile              ← Must be here
├── .dockerignore
├── src/
│   └── eShopLite.StoreFx/
├── infra/
│   └── main.bicep
└── scripts/
    ├── deploy.ps1          ← Run from parent directory
    └── deploy.sh
```

---

## Issue 2: ACR Name Already Exists

### Error Message
```
ERROR: The registry name 'eshopliteacr' is already taken.
```

### Solution
Use a unique ACR name:

```powershell
.\scripts\deploy.ps1 `
    -SubscriptionId "YOUR_SUB_ID" `
    -AcrName "eshopliteacr12345"  # Add random suffix
```

---

## Issue 3: Insufficient Azure Permissions

### Error Message
```
ERROR: The client does not have authorization to perform action
```

### Solution
Ensure your Azure account has:
- Contributor or Owner role on the subscription/resource group
- Permission to create Container Apps, ACR, and other resources

Check your permissions:
```bash
az role assignment list --assignee YOUR_EMAIL@domain.com
```

---

## Issue 4: Docker Not Running

### Error Message
```
Cannot connect to the Docker daemon
```

### Solution
1. Start Docker Desktop
2. Wait for Docker to fully initialize
3. Verify Docker is running:
   ```bash
   docker ps
   ```

---

## Issue 5: Azure CLI Not Logged In

### Error Message
```
Please run 'az login' to setup account.
```

### Solution
Login to Azure:
```bash
az login
az account list --output table
az account set --subscription "YOUR_SUBSCRIPTION_ID"
```

---

## Issue 6: Bicep Template Not Found

### Error Message
```
ERROR: Bicep template not found at [path]
```

### Solution
Verify the infrastructure files exist:

```powershell
# Check Bicep template
Test-Path .\infra\main.bicep
# Should return: True

# Check parameters file
Test-Path .\infra\main.parameters.json
# Should return: True
```

If missing, ensure all deployment files were created properly.

---

## Issue 7: .NET 10 SDK Not Found

### Error Message (during Docker build)
```
Unable to locate .NET SDK
```

### Solution
The Dockerfile uses `mcr.microsoft.com/dotnet/sdk:10.0` which will be available when .NET 10 is released.

**For now (preview):**
Update Dockerfile to use latest available version:
```dockerfile
FROM mcr.microsoft.com/dotnet/sdk:9.0 AS build
# ...
FROM mcr.microsoft.com/dotnet/aspnet:9.0 AS final
```

---

## Issue 8: Build Context Too Large

### Error Message
```
Sending build context to Docker daemon... (taking a long time)
```

### Solution
1. Ensure `.dockerignore` file exists and includes:
   ```
   **/bin
   **/obj
   **/node_modules
   **/.git
   **/.vs
   ```

2. Clean the solution:
   ```bash
   dotnet clean
   ```

---

## Issue 9: Insufficient Resources

### Error Message
```
QuotaExceeded: The requested resource count exceeds the allowed limit
```

### Solution
1. Check your subscription quotas in Azure Portal
2. Request quota increase if needed
3. Delete unused resources:
   ```bash
   az containerapp list --output table
   az group list --output table
   ```

---

## Issue 10: Deployment Timeout

### Error Message
```
Deployment failed. Correlation ID: xxxxx
```

### Solution
1. Check deployment status:
   ```bash
   az deployment group show \
     --resource-group eshoplite-rg \
     --name [deployment-name]
   ```

2. View deployment logs:
   ```bash
   az deployment group list \
     --resource-group eshoplite-rg \
     --output table
   ```

3. Retry deployment with increased timeout if needed

---

## Quick Diagnostic Commands

### Check Everything Before Deploying
```powershell
# Check Dockerfile
Test-Path .\Dockerfile

# Check infrastructure
Test-Path .\infra\main.bicep

# Check Docker
docker ps

# Check Azure CLI
az account show

# Check current directory
Get-Location
# Should be: C:\path\to\solution-root (not ...\scripts)
```

---

## Getting Help

If you're still experiencing issues:

1. **Check logs**:
   ```bash
   az containerapp logs show \
     --name eshoplite-store \
     --resource-group eshoplite-rg \
     --tail 100
   ```

2. **Review Azure Portal** for detailed error messages

3. **Consult documentation**:
   - `docs/DEPLOYMENT.md` - Full deployment guide
   - `docs/DEPLOYMENT-CHECKLIST.md` - Step-by-step checklist

4. **Azure Support**: https://azure.microsoft.com/support/

---

## Prevention Checklist

Before running deployment:

- [ ] In solution root directory (not `scripts/`)
- [ ] Docker Desktop running
- [ ] Azure CLI installed and logged in
- [ ] Subscription ID ready
- [ ] Dockerfile exists in current directory
- [ ] .NET SDK available (or Dockerfile updated for current version)
- [ ] Sufficient Azure permissions
- [ ] Unique ACR name chosen (if default conflicts)

---

**Remember**: Most issues are caused by running the script from the wrong directory. Always run from the solution root! ✅
