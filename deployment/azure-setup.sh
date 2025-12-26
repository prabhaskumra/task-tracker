#!/bin/bash

################################################################################
# Azure Infrastructure Setup Script
# Creates all required Azure resources for Task Tracker deployment
################################################################################

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Default configuration (can be overridden via environment variables)
RESOURCE_GROUP="${RESOURCE_GROUP:-task-tracker-rg}"
LOCATION="${LOCATION:-eastus}"
APP_SERVICE_PLAN="${APP_SERVICE_PLAN:-task-tracker-plan}"
BACKEND_APP_NAME="${BACKEND_APP_NAME:-task-tracker-api-$(date +%s)}"
FRONTEND_APP_NAME="${FRONTEND_APP_NAME:-task-tracker-web-$(date +%s)}"
SKU="${SKU:-B1}"  # Basic tier - B1, F1 for free tier

echo -e "${GREEN}================================${NC}"
echo -e "${GREEN}Azure Infrastructure Setup${NC}"
echo -e "${GREEN}================================${NC}"
echo ""
echo "Configuration:"
echo "  Resource Group: $RESOURCE_GROUP"
echo "  Location: $LOCATION"
echo "  App Service Plan: $APP_SERVICE_PLAN"
echo "  Backend App: $BACKEND_APP_NAME"
echo "  Frontend App: $FRONTEND_APP_NAME"
echo "  SKU: $SKU"
echo ""

# Check if Azure CLI is installed
if ! command -v az &> /dev/null; then
    echo -e "${RED}Error: Azure CLI is not installed.${NC}"
    echo "Install it from: https://docs.microsoft.com/en-us/cli/azure/install-azure-cli"
    exit 1
fi

# Check if logged in to Azure
echo -e "${YELLOW}Checking Azure login status...${NC}"
if ! az account show &> /dev/null; then
    echo -e "${RED}Not logged in to Azure. Running 'az login'...${NC}"
    az login
fi

# Get subscription ID
SUBSCRIPTION_ID=$(az account show --query id -o tsv)
echo -e "${GREEN}Using subscription: $SUBSCRIPTION_ID${NC}"
echo ""

# Create Resource Group
echo -e "${YELLOW}Creating Resource Group...${NC}"
if az group show --name "$RESOURCE_GROUP" &> /dev/null; then
    echo -e "${YELLOW}Resource Group '$RESOURCE_GROUP' already exists. Skipping...${NC}"
else
    az group create \
        --name "$RESOURCE_GROUP" \
        --location "$LOCATION" \
        --output none
    echo -e "${GREEN}✓ Resource Group created${NC}"
fi

# Create App Service Plan
echo -e "${YELLOW}Creating App Service Plan...${NC}"
if az appservice plan show --name "$APP_SERVICE_PLAN" --resource-group "$RESOURCE_GROUP" &> /dev/null; then
    echo -e "${YELLOW}App Service Plan '$APP_SERVICE_PLAN' already exists. Skipping...${NC}"
else
    az appservice plan create \
        --name "$APP_SERVICE_PLAN" \
        --resource-group "$RESOURCE_GROUP" \
        --location "$LOCATION" \
        --is-linux \
        --sku "$SKU" \
        --output none
    echo -e "${GREEN}✓ App Service Plan created${NC}"
fi

# Create Backend App Service (.NET 9.0)
echo -e "${YELLOW}Creating Backend App Service...${NC}"
if az webapp show --name "$BACKEND_APP_NAME" --resource-group "$RESOURCE_GROUP" &> /dev/null; then
    echo -e "${YELLOW}Backend App '$BACKEND_APP_NAME' already exists. Skipping...${NC}"
else
    az webapp create \
        --name "$BACKEND_APP_NAME" \
        --resource-group "$RESOURCE_GROUP" \
        --plan "$APP_SERVICE_PLAN" \
        --runtime "DOTNETCORE:9.0" \
        --output none
    echo -e "${GREEN}✓ Backend App Service created${NC}"
fi

# Configure Backend App Settings
echo -e "${YELLOW}Configuring Backend App Settings...${NC}"
BACKEND_URL="https://${BACKEND_APP_NAME}.azurewebsites.net"
FRONTEND_URL="https://${FRONTEND_APP_NAME}.azurewebsites.net"

az webapp config appsettings set \
    --name "$BACKEND_APP_NAME" \
    --resource-group "$RESOURCE_GROUP" \
    --settings \
        ASPNETCORE_ENVIRONMENT="Production" \
        WEBSITE_RUN_FROM_PACKAGE="1" \
    --output none

echo -e "${GREEN}✓ Backend App Settings configured${NC}"

# Create Frontend App Service (Node.js for static hosting)
echo -e "${YELLOW}Creating Frontend App Service...${NC}"
if az webapp show --name "$FRONTEND_APP_NAME" --resource-group "$RESOURCE_GROUP" &> /dev/null; then
    echo -e "${YELLOW}Frontend App '$FRONTEND_APP_NAME' already exists. Skipping...${NC}"
else
    az webapp create \
        --name "$FRONTEND_APP_NAME" \
        --resource-group "$RESOURCE_GROUP" \
        --plan "$APP_SERVICE_PLAN" \
        --runtime "NODE:20-lts" \
        --output none
    echo -e "${GREEN}✓ Frontend App Service created${NC}"
fi

# Configure Frontend App Settings
echo -e "${YELLOW}Configuring Frontend App Settings...${NC}"
az webapp config appsettings set \
    --name "$FRONTEND_APP_NAME" \
    --resource-group "$RESOURCE_GROUP" \
    --settings \
        WEBSITE_NODE_DEFAULT_VERSION="20-lts" \
    --output none

echo -e "${GREEN}✓ Frontend App Settings configured${NC}"

# Enable HTTPS only
echo -e "${YELLOW}Enabling HTTPS only for both apps...${NC}"
az webapp update \
    --name "$BACKEND_APP_NAME" \
    --resource-group "$RESOURCE_GROUP" \
    --https-only true \
    --output none

az webapp update \
    --name "$FRONTEND_APP_NAME" \
    --resource-group "$RESOURCE_GROUP" \
    --https-only true \
    --output none

echo -e "${GREEN}✓ HTTPS only enabled${NC}"

# Output summary
echo ""
echo -e "${GREEN}================================${NC}"
echo -e "${GREEN}Deployment Complete!${NC}"
echo -e "${GREEN}================================${NC}"
echo ""
echo "Resource Details:"
echo "  Resource Group: $RESOURCE_GROUP"
echo "  Subscription ID: $SUBSCRIPTION_ID"
echo ""
echo "Backend API:"
echo "  Name: $BACKEND_APP_NAME"
echo "  URL: $BACKEND_URL"
echo ""
echo "Frontend Web:"
echo "  Name: $FRONTEND_APP_NAME"
echo "  URL: $FRONTEND_URL"
echo ""
echo -e "${YELLOW}Next Steps:${NC}"
echo "1. Update backend/task-tracker.api/appsettings.json with:"
echo "   \"AllowedOrigins\": [\"$FRONTEND_URL\"]"
echo ""
echo "2. Update clients/task-tracker.web/src/environments/environment.ts with:"
echo "   apiUrl: '$BACKEND_URL/tasks'"
echo ""
echo "3. Configure GitHub Secrets (if using GitHub Actions):"
echo "   AZURE_SUBSCRIPTION_ID=$SUBSCRIPTION_ID"
echo "   RESOURCE_GROUP_NAME=$RESOURCE_GROUP"
echo "   BACKEND_APP_NAME=$BACKEND_APP_NAME"
echo "   FRONTEND_APP_NAME=$FRONTEND_APP_NAME"
echo ""
echo "4. Create Azure Service Principal for GitHub Actions:"
echo "   az ad sp create-for-rbac --name \"task-tracker-deploy\" \\"
echo "     --role contributor \\"
echo "     --scopes /subscriptions/$SUBSCRIPTION_ID/resourceGroups/$RESOURCE_GROUP \\"
echo "     --sdk-auth"
echo ""
echo "   Save the JSON output as GitHub secret: AZURE_CREDENTIALS"
echo ""
echo -e "${GREEN}You can now deploy using the deployment scripts!${NC}"

