#!/bin/bash

################################################################################
# Frontend Deployment Script
# Builds and deploys the Angular app to Azure App Service
################################################################################

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}================================${NC}"
echo -e "${GREEN}Frontend Deployment${NC}"
echo -e "${GREEN}================================${NC}"
echo ""

# Configuration from environment variables
RESOURCE_GROUP="${RESOURCE_GROUP:-}"
FRONTEND_APP_NAME="${FRONTEND_APP_NAME:-}"
PROJECT_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
FRONTEND_PATH="$PROJECT_ROOT/clients/task-tracker.web"
DIST_PATH="$FRONTEND_PATH/dist/task-tracker.web/browser"

# Validate required environment variables
if [ -z "$RESOURCE_GROUP" ] || [ -z "$FRONTEND_APP_NAME" ]; then
    echo -e "${RED}Error: Required environment variables not set${NC}"
    echo "Please set:"
    echo "  RESOURCE_GROUP"
    echo "  FRONTEND_APP_NAME"
    echo ""
    echo "Example:"
    echo "  export RESOURCE_GROUP='task-tracker-rg'"
    echo "  export FRONTEND_APP_NAME='task-tracker-web-123456'"
    exit 1
fi

echo "Configuration:"
echo "  Resource Group: $RESOURCE_GROUP"
echo "  Frontend App: $FRONTEND_APP_NAME"
echo "  Project Path: $FRONTEND_PATH"
echo ""

# Check if npm is installed
if ! command -v npm &> /dev/null; then
    echo -e "${RED}Error: npm is not installed.${NC}"
    echo "Install Node.js and npm from: https://nodejs.org/"
    exit 1
fi

# Check if Azure CLI is installed
if ! command -v az &> /dev/null; then
    echo -e "${RED}Error: Azure CLI is not installed.${NC}"
    echo "Install it from: https://docs.microsoft.com/en-us/cli/azure/install-azure-cli"
    exit 1
fi

# Verify Azure login
echo -e "${YELLOW}Verifying Azure login...${NC}"
if ! az account show &> /dev/null; then
    echo -e "${RED}Not logged in to Azure. Please run 'az login'${NC}"
    exit 1
fi
echo -e "${GREEN}✓ Azure login verified${NC}"

# Check if resource group exists, create if not
echo -e "${YELLOW}Checking if resource group exists...${NC}"
if ! az group show --name "$RESOURCE_GROUP" &> /dev/null; then
    echo -e "${YELLOW}Resource group '$RESOURCE_GROUP' not found. Creating...${NC}"
    LOCATION="${LOCATION:-eastus}"
    az group create --name "$RESOURCE_GROUP" --location "$LOCATION" --output none
    echo -e "${GREEN}✓ Resource group created${NC}"
else
    echo -e "${GREEN}✓ Resource group exists${NC}"
fi

# Check if app service exists, create if not
echo -e "${YELLOW}Checking if frontend app service exists...${NC}"
if ! az webapp show --name "$FRONTEND_APP_NAME" --resource-group "$RESOURCE_GROUP" &> /dev/null; then
    echo -e "${YELLOW}Frontend app '$FRONTEND_APP_NAME' not found. Creating infrastructure...${NC}"
    
    # Need app service plan name
    APP_SERVICE_PLAN="${APP_SERVICE_PLAN:-task-tracker-plan}"
    SKU="${SKU:-B1}"
    
    # Create app service plan if it doesn't exist
    if ! az appservice plan show --name "$APP_SERVICE_PLAN" --resource-group "$RESOURCE_GROUP" &> /dev/null; then
        echo -e "${YELLOW}Creating App Service Plan...${NC}"
        LOCATION="${LOCATION:-eastus}"
        az appservice plan create \
            --name "$APP_SERVICE_PLAN" \
            --resource-group "$RESOURCE_GROUP" \
            --location "$LOCATION" \
            --is-linux \
            --sku "$SKU" \
            --output none
        echo -e "${GREEN}✓ App Service Plan created${NC}"
    fi
    
    # Create frontend app service
    echo -e "${YELLOW}Creating Frontend App Service...${NC}"
    az webapp create \
        --name "$FRONTEND_APP_NAME" \
        --resource-group "$RESOURCE_GROUP" \
        --plan "$APP_SERVICE_PLAN" \
        --runtime "NODE:20-lts" \
        --output none
    
    # Configure app settings
    az webapp config appsettings set \
        --name "$FRONTEND_APP_NAME" \
        --resource-group "$RESOURCE_GROUP" \
        --settings WEBSITE_NODE_DEFAULT_VERSION="20-lts" \
        --output none
    
    # Enable HTTPS only
    az webapp update \
        --name "$FRONTEND_APP_NAME" \
        --resource-group "$RESOURCE_GROUP" \
        --https-only true \
        --output none
    
    echo -e "${GREEN}✓ Frontend App Service created${NC}"
else
    echo -e "${GREEN}✓ Frontend app service exists${NC}"
fi

# Navigate to frontend directory
cd "$FRONTEND_PATH"

# FORCE CLEAN - Remove all build artifacts and node_modules cache
echo -e "${YELLOW}Cleaning build artifacts and cache...${NC}"
rm -rf dist/
rm -rf .angular/
rm -rf node_modules/.cache/
echo -e "${GREEN}✓ Build artifacts cleaned${NC}"

# Update environment.ts with actual backend URL (hardcode for production build)
BACKEND_URL="https://${BACKEND_APP_NAME}.azurewebsites.net"
echo -e "${YELLOW}Updating environment.ts with backend URL: $BACKEND_URL${NC}"

cat > "src/environments/environment.ts" << EOF
export const environment = {
  production: true,
  apiUrl: '${BACKEND_URL}/tasks'
};
EOF

echo -e "${GREEN}✓ Environment configuration updated${NC}"

# Display the updated environment file for verification
echo -e "${YELLOW}Current environment.ts:${NC}"
cat "src/environments/environment.ts"
echo ""

# Install dependencies
echo -e "${YELLOW}Installing npm dependencies...${NC}"
# Use npm install instead of npm ci to allow package-lock.json updates
npm install --prefer-offline --no-audit
echo -e "${GREEN}✓ Dependencies installed${NC}"

# Build the Angular app
echo -e "${YELLOW}Building Angular application...${NC}"
npm run build
echo -e "${GREEN}✓ Build completed${NC}"

# Verify dist directory exists
if [ ! -d "$DIST_PATH" ]; then
    echo -e "${RED}Error: Build output not found at $DIST_PATH${NC}"
    exit 1
fi

# Create deployment package
echo -e "${YELLOW}Creating deployment package...${NC}"
cd "$DIST_PATH"
ZIP_FILE="$FRONTEND_PATH/frontend-deploy.zip"

if [ -f "$ZIP_FILE" ]; then
    rm "$ZIP_FILE"
fi

zip -r "$ZIP_FILE" . > /dev/null
echo -e "${GREEN}✓ Deployment package created${NC}"

# Deploy to Azure
echo -e "${YELLOW}Deploying to Azure App Service...${NC}"
az webapp deploy \
    --resource-group "$RESOURCE_GROUP" \
    --name "$FRONTEND_APP_NAME" \
    --src-path "$ZIP_FILE" \
    --type zip \
    --async false

echo -e "${GREEN}✓ Frontend deployed successfully${NC}"

# Configure startup command for static site hosting
echo -e "${YELLOW}Configuring static site hosting...${NC}"
az webapp config set \
    --resource-group "$RESOURCE_GROUP" \
    --name "$FRONTEND_APP_NAME" \
    --startup-file "pm2 serve /home/site/wwwroot --no-daemon --spa"

echo -e "${GREEN}✓ Static site hosting configured${NC}"

# Restart the app to clear any server-side cache
echo -e "${YELLOW}Restarting app to clear cache...${NC}"
az webapp restart \
    --resource-group "$RESOURCE_GROUP" \
    --name "$FRONTEND_APP_NAME"

echo -e "${GREEN}✓ App restarted${NC}"

# Get the app URL
APP_URL="https://${FRONTEND_APP_NAME}.azurewebsites.net"
echo ""
echo -e "${GREEN}Frontend URL: $APP_URL${NC}"

# Cleanup
echo -e "${YELLOW}Cleaning up temporary files...${NC}"
rm -f "$ZIP_FILE"
echo -e "${GREEN}✓ Cleanup completed${NC}"

echo ""
echo -e "${GREEN}================================${NC}"
echo -e "${GREEN}Frontend Deployment Complete!${NC}"
echo -e "${GREEN}================================${NC}"

