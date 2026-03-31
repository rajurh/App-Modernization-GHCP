# eShopLite - Azure Container Apps Deployment

[![Deploy to Azure](https://aka.ms/deploytoazurebutton)](https://portal.azure.com/#create/Microsoft.Template/uri/https%3A%2F%2Fraw.githubusercontent.com%2FYOUR_REPO%2Fmain%2Finfra%2Fmain.json)

A production-ready deployment configuration for running eShopLite .NET 10 Blazor application on Azure Container Apps.

## 🌟 Features

- **Auto-scaling**: Automatically scales from 1-3 replicas based on HTTP traffic
- **Health Monitoring**: Liveness and readiness probes for reliable deployments
- **Application Insights**: Built-in telemetry and monitoring
- **Secure**: HTTPS-only ingress, ACR integration with credentials
- **CI/CD Ready**: GitHub Actions workflow included
- **Cost-Optimized**: Pay only for what you use with automatic scale-to-zero capability

## 📁 Project Structure

```
├── .github/
│   └── workflows/
│       └── deploy-container-apps.yml    # GitHub Actions CI/CD pipeline
├── docs/
│   ├── DEPLOYMENT.md                     # Detailed deployment guide
│   └── QUICKSTART.md                     # Quick start guide
├── infra/
│   ├── main.bicep                        # Infrastructure as Code (Bicep)
│   └── main.parameters.json              # Deployment parameters
├── scripts/
│   ├── deploy.ps1                        # PowerShell deployment script
│   └── deploy.sh                         # Bash deployment script
├── src/
│   └── eShopLite.StoreFx/               # .NET 10 application
├── Dockerfile                            # Multi-stage Docker build
└── .dockerignore                         # Docker ignore rules
```

## 🚀 Quick Start

### Prerequisites
- [Azure CLI](https://docs.microsoft.com/cli/azure/install-azure-cli)
- [Docker](https://docs.docker.com/get-docker/)
- Azure subscription

### Option 1: Automated Script (Recommended)

**PowerShell (Windows):**
```powershell
.\scripts\deploy.ps1 -SubscriptionId "YOUR_SUBSCRIPTION_ID"
```

**Bash (Linux/Mac):**
```bash
chmod +x scripts/deploy.sh
./scripts/deploy.sh YOUR_SUBSCRIPTION_ID
```

### Option 2: Manual Deployment

See [docs/QUICKSTART.md](docs/QUICKSTART.md) for step-by-step manual deployment instructions.

### Option 3: CI/CD with GitHub Actions

1. Fork this repository
2. Set up GitHub secrets (see [docs/DEPLOYMENT.md](docs/DEPLOYMENT.md#option-2-automated-cicd-with-github-actions))
3. Push to `main` branch to trigger deployment

## 🏗️ Architecture

```
Azure Container Apps Environment
├── Container App (eShopLite)
│   ├── Min replicas: 1
│   ├── Max replicas: 3
│   ├── CPU: 0.5 cores
│   ├── Memory: 1 GB
│   └── Port: 8080
├── Application Insights
│   └── Telemetry & Monitoring
├── Log Analytics Workspace
│   └── Centralized Logging
└── Azure Container Registry
    └── Private Container Images
```

## 🔧 Configuration

### Environment Variables

Configure via `infra/main.bicep`:

| Variable | Default | Description |
|----------|---------|-------------|
| `environmentName` | `eshoplite-env` | Container Apps environment name |
| `containerAppName` | `eshoplite-store` | Container app name |
| `location` | `eastus` | Azure region |
| `minReplicas` | `1` | Minimum replica count |
| `maxReplicas` | `3` | Maximum replica count |
| `cpuCore` | `0.5` | CPU cores per replica |
| `memorySize` | `1Gi` | Memory per replica |
| `targetPort` | `8080` | Container port |

### Scaling Rules

HTTP-based auto-scaling:
- Trigger: 100 concurrent requests
- Scale up: Adds replicas when threshold exceeded
- Scale down: Removes replicas during low traffic

### Resource Allocation

- **Development**: 0.25 CPU, 0.5 GB RAM
- **Production**: 0.5 CPU, 1 GB RAM (current)
- **High-load**: 1 CPU, 2 GB RAM

## 📊 Monitoring & Logging

### View Live Logs
```bash
az containerapp logs show \
  --name eshoplite-store \
  --resource-group eshoplite-rg \
  --follow
```

### Application Insights
Access metrics in Azure Portal:
- Performance metrics
- Request rates
- Failure analysis
- Application map

### Log Analytics Queries
```kql
ContainerAppConsoleLogs_CL
| where ContainerAppName_s == "eshoplite-store"
| order by TimeGenerated desc
| take 100
```

## 🔄 Update Deployment

```bash
# Build new version
docker build -t eshopliteacr.azurecr.io/eshoplite-store:v2 .

# Push to registry
docker push eshopliteacr.azurecr.io/eshoplite-store:v2

# Update container app
az containerapp update \
  --name eshoplite-store \
  --resource-group eshoplite-rg \
  --image eshopliteacr.azurecr.io/eshoplite-store:v2
```

## 🛡️ Security

- ✅ HTTPS-only ingress
- ✅ Private container registry (ACR)
- ✅ Managed identities support
- ✅ Secrets stored securely
- ✅ Network isolation available

## 💰 Cost Estimation

**Estimated monthly cost** (24/7 single replica):
- Container Apps: ~$50/month
- Log Analytics: ~$15/month
- Application Insights: ~$5/month
- **Total**: ~$70/month

*Auto-scaling can reduce costs during low-traffic periods.*

## 🧪 Local Testing

### Test Dockerfile Locally
```bash
docker build -t eshoplite-local .
docker run -p 8080:8080 eshoplite-local
```

Access at: http://localhost:8080

## 🧹 Cleanup

Remove all Azure resources:
```bash
az group delete --name eshoplite-rg --yes --no-wait
```

## 📚 Documentation

- [Quick Start Guide](docs/QUICKSTART.md) - Get started in 5 minutes
- [Deployment Guide](docs/DEPLOYMENT.md) - Comprehensive deployment documentation
- [Deployment Checklist](docs/DEPLOYMENT-CHECKLIST.md) - Step-by-step validation
- [Troubleshooting Guide](docs/TROUBLESHOOTING.md) - Common issues and solutions
- [Azure Container Apps Docs](https://docs.microsoft.com/azure/container-apps/)

## 🐛 Troubleshooting

### Common Issues

**Container won't start:**
```bash
az containerapp logs show --name eshoplite-store --resource-group eshoplite-rg --tail 100
```

**Can't access application:**
- Verify ingress is enabled: Check Azure Portal
- Ensure HTTPS is used (HTTP redirects to HTTPS)

**Build failures:**
- Verify .NET 10 SDK is available
- Check Dockerfile paths are correct

See [DEPLOYMENT.md](docs/DEPLOYMENT.md#-troubleshooting) for more troubleshooting tips.

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test locally
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License.

## 🆘 Support

- **Azure Support**: [Azure Support Portal](https://azure.microsoft.com/support/)
- **Issues**: [GitHub Issues](https://github.com/YOUR_REPO/issues)
- **Documentation**: [Azure Container Apps](https://docs.microsoft.com/azure/container-apps/)

---

**Made with ❤️ for .NET 10 and Azure Container Apps**
