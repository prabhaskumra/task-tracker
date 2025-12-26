# Task Tracker - Azure Deployment

This directory contains all the scripts and configuration needed to deploy the Task Tracker application to Azure App Services.

## 📋 Prerequisites

Before deploying, ensure you have:

- **Azure CLI** installed ([Installation Guide](https://docs.microsoft.com/en-us/cli/azure/install-azure-cli))
  ```bash
  # macOS
  brew install azure-cli
  
  # Windows
  winget install Microsoft.AzureCLI
  
  # Linux
  curl -sL https://aka.ms/InstallAzureCLIDeb | sudo bash
  ```

- **Azure Subscription** with appropriate permissions
- **.NET 9.0 SDK** installed ([Download](https://dotnet.microsoft.com/download))
- **Node.js 20+** and npm installed ([Download](https://nodejs.org/))

## 🚀 Quick Start

### 1. Initial Azure Setup (One-Time)

```bash
# Login to Azure
az login

# Create .env file from template
cp .env.example .env

# Edit .env and set your values
# IMPORTANT: Backend and frontend app names must be globally unique!
nano .env

# Run the infrastructure setup script
chmod +x azure-setup.sh
./azure-setup.sh
```

This will create:
- Resource Group
- App Service Plan (shared between both apps)
- Backend App Service (.NET 9.0)
- Frontend App Service (Node.js 20-lts)

**Note the URLs** that are displayed at the end - you'll need them!

### 2. Update Configuration Files

After running `azure-setup.sh`, update these files with your actual Azure URLs:

**Backend CORS Configuration:**
Edit `backend/task-tracker.api/appsettings.json`:
```json
{
  "Cors": {
    "AllowedOrigins": [
      "http://localhost:4200",
      "https://YOUR-FRONTEND-APP-NAME.azurewebsites.net"
    ]
  }
}
```

**Frontend API URL:**
Edit `clients/task-tracker.web/src/environments/environment.ts`:
```typescript
export const environment = {
  production: true,
  apiUrl: 'https://YOUR-BACKEND-APP-NAME.azurewebsites.net/tasks'
};
```

### 3. Deploy the Applications

#### Option A: Deploy Everything (Recommended)
```bash
# From the deployment directory
cd deployment
source .env  # Load environment variables
./deploy-all.sh
```

#### Option B: Deploy Individually
```bash
# Deploy backend only
./deploy-backend.sh

# Deploy frontend only
./deploy-frontend.sh
```

## 🤖 GitHub Actions Setup (CI/CD)

To enable automatic deployment on PR merge to main:

### 1. Create Azure Service Principal

```bash
# Replace with your subscription ID and resource group
az ad sp create-for-rbac --name "task-tracker-deploy" \
  --role contributor \
  --scopes /subscriptions/YOUR-SUBSCRIPTION-ID/resourceGroups/YOUR-RESOURCE-GROUP \
  --sdk-auth
```

This will output JSON like:
```json
{
  "clientId": "...",
  "clientSecret": "...",
  "subscriptionId": "...",
  "tenantId": "...",
  ...
}
```

### 2. Configure GitHub Secrets

Go to your GitHub repository → Settings → Secrets and variables → Actions → New repository secret

Add these secrets:

| Secret Name | Value | Example |
|------------|-------|---------|
| `AZURE_CREDENTIALS` | Full JSON output from step 1 | `{"clientId":"...","clientSecret":"..."}` |
| `AZURE_SUBSCRIPTION_ID` | Your Azure subscription ID | `12345678-1234-1234-1234-123456789012` |
| `RESOURCE_GROUP_NAME` | Your resource group name | `task-tracker-rg` |
| `BACKEND_APP_NAME` | Your backend app service name | `task-tracker-api-123456` |
| `FRONTEND_APP_NAME` | Your frontend app service name | `task-tracker-web-123456` |

### 3. Trigger Deployment

The workflow in `.github/workflows/deploy.yml` will automatically run when:
- A PR is merged to the `main` branch
- You manually trigger it from the Actions tab

## 📝 Deployment Scripts

### `azure-setup.sh`
Creates all Azure infrastructure. Only needs to be run once.

**Environment Variables:**
- `RESOURCE_GROUP` - Resource group name
- `LOCATION` - Azure region (default: eastus)
- `APP_SERVICE_PLAN` - App Service Plan name
- `BACKEND_APP_NAME` - Backend app name (must be globally unique)
- `FRONTEND_APP_NAME` - Frontend app name (must be globally unique)
- `SKU` - Pricing tier (default: B1)

### `deploy-backend.sh`
Builds and deploys the .NET API.

**What it does:**
1. Restores NuGet packages
2. Builds the project in Release mode
3. Publishes to output folder
4. Creates deployment zip
5. Deploys to Azure App Service

### `deploy-frontend.sh`
Builds and deploys the Angular web app.

**What it does:**
1. Installs npm dependencies
2. Builds Angular app for production
3. Creates deployment zip
4. Deploys to Azure App Service
5. Configures static site hosting

### `deploy-all.sh`
Master script that orchestrates both deployments sequentially.

**Features:**
- Loads configuration from `.env` file
- Verifies Azure login
- Confirms deployment before proceeding
- Deploys backend first, then frontend
- Provides deployment summary

## 🔧 Configuration Files

### `.env`
Contains environment-specific configuration. **Do not commit this file!**

### `.env.example`
Template for the `.env` file. Copy and customize this.

### `web.config`
IIS configuration for Angular SPA routing (in `clients/task-tracker.web/`).
Ensures all routes redirect to `index.html` for client-side routing.

## 💰 Cost Considerations

### Pricing Tiers

| Tier | Monthly Cost* | CPU | RAM | Features |
|------|--------------|-----|-----|----------|
| F1 (Free) | $0 | Shared | 1 GB | 60 CPU mins/day, no custom domains |
| B1 (Basic) | ~$13 | 1 core | 1.75 GB | Always on, custom domains |
| S1 (Standard) | ~$70 | 1 core | 1.75 GB | Staging slots, auto-scaling |
| P1V2 (Premium) | ~$146 | 1 core | 3.5 GB | Enhanced performance |

*Prices are approximate and vary by region

### Cost Optimization Tips

1. **Share App Service Plan**: Both apps use the same plan (already configured)
2. **Start with B1**: Good balance of cost and features for production
3. **Use F1 for Testing**: Free tier for development/testing environments
4. **Set Auto-Shutdown**: Use Azure Automation to stop apps during off-hours
5. **Monitor Usage**: Set up Azure Cost Management alerts

## 🔍 Monitoring and Troubleshooting

### View Application Logs

```bash
# Backend logs
az webapp log tail --name $BACKEND_APP_NAME --resource-group $RESOURCE_GROUP

# Frontend logs
az webapp log tail --name $FRONTEND_APP_NAME --resource-group $RESOURCE_GROUP
```

### Common Issues

#### 1. App Returns 502/503 Error
**Solution:** App may be starting up. Wait 2-3 minutes and try again.

```bash
# Check app status
az webapp show --name $BACKEND_APP_NAME --resource-group $RESOURCE_GROUP --query state
```

#### 2. CORS Errors in Browser
**Solution:** Verify frontend URL is in backend's `appsettings.json` CORS config.

#### 3. Angular Routes Return 404
**Solution:** Ensure `web.config` is included in the build output.

#### 4. Deployment Script Fails - "App Not Found"
**Solution:** Run `azure-setup.sh` first to create the infrastructure.

### Enable Detailed Logging

```bash
# Enable application logging
az webapp log config --name $BACKEND_APP_NAME \
  --resource-group $RESOURCE_GROUP \
  --application-logging filesystem \
  --level verbose
```

## 🔐 Security Considerations

1. **HTTPS Only**: Already configured in setup script
2. **Secrets Management**: Use Azure Key Vault for production secrets
3. **CORS**: Keep allowed origins restrictive (only your frontend URL)
4. **API Keys**: Never commit sensitive values to git
5. **Environment Variables**: Use Azure App Settings for sensitive config

## 🔄 Updates and Rollbacks

### Update Application
Just re-run the deployment script after making code changes:
```bash
./deploy-all.sh
```

### Rollback to Previous Version
```bash
# List deployment history
az webapp deployment list --name $BACKEND_APP_NAME --resource-group $RESOURCE_GROUP

# Rollback to specific deployment
az webapp deployment rollback --name $BACKEND_APP_NAME \
  --resource-group $RESOURCE_GROUP \
  --slot production
```

## 📊 Data Persistence Note

⚠️ **Important:** The application currently uses **in-memory storage**. This means:
- Data is lost when the app restarts
- Not suitable for production use with real data
- Azure restarts apps periodically for maintenance

**Future Enhancement:** Consider adding a database:
- Azure Cosmos DB (NoSQL, serverless option)
- Azure SQL Database (Relational)
- Azure Database for PostgreSQL

## 🆘 Support

For Azure-specific issues:
- [Azure Documentation](https://docs.microsoft.com/azure)
- [Azure CLI Reference](https://docs.microsoft.com/cli/azure)
- [App Service Documentation](https://docs.microsoft.com/azure/app-service)

For application issues:
- Check the main project README
- Review application logs in Azure Portal

## 🧹 Cleanup

To delete all Azure resources and stop incurring costs:

```bash
# This will delete EVERYTHING in the resource group!
az group delete --name $RESOURCE_GROUP --yes --no-wait
```

⚠️ **Warning:** This action cannot be undone!

