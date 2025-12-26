#!/bin/bash

################################################################################
# Backend Deployment Script
# Builds and deploys the .NET API to Azure App Service
################################################################################

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}================================${NC}"
echo -e "${GREEN}Backend Deployment${NC}"
echo -e "${GREEN}================================${NC}"
echo ""

# Configuration from environment variables
RESOURCE_GROUP="${RESOURCE_GROUP:-}"
BACKEND_APP_NAME="${BACKEND_APP_NAME:-}"
PROJECT_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
BACKEND_PATH="$PROJECT_ROOT/backend/task-tracker.api"
OUTPUT_PATH="$BACKEND_PATH/publish"

# Validate required environment variables
if [ -z "$RESOURCE_GROUP" ] || [ -z "$BACKEND_APP_NAME" ]; then
    echo -e "${RED}Error: Required environment variables not set${NC}"
    echo "Please set:"
    echo "  RESOURCE_GROUP"
    echo "  BACKEND_APP_NAME"
    echo ""
    echo "Example:"
    echo "  export RESOURCE_GROUP='task-tracker-rg'"
    echo "  export BACKEND_APP_NAME='task-tracker-api-123456'"
    exit 1
fi

echo "Configuration:"
echo "  Resource Group: $RESOURCE_GROUP"
echo "  Backend App: $BACKEND_APP_NAME"
echo "  Project Path: $BACKEND_PATH"
echo ""

# Check if dotnet is installed
if ! command -v dotnet &> /dev/null; then
    echo -e "${RED}Error: .NET SDK is not installed.${NC}"
    echo "Install it from: https://dotnet.microsoft.com/download"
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
echo -e "${YELLOW}Checking if backend app service exists...${NC}"
if ! az webapp show --name "$BACKEND_APP_NAME" --resource-group "$RESOURCE_GROUP" &> /dev/null; then
    echo -e "${YELLOW}Backend app '$BACKEND_APP_NAME' not found. Creating infrastructure...${NC}"
    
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
    
    # Create backend app service
    echo -e "${YELLOW}Creating Backend App Service...${NC}"
    az webapp create \
        --name "$BACKEND_APP_NAME" \
        --resource-group "$RESOURCE_GROUP" \
        --plan "$APP_SERVICE_PLAN" \
        --runtime "DOTNETCORE:9.0" \
        --output none
    
    # Configure app settings
    az webapp config appsettings set \
        --name "$BACKEND_APP_NAME" \
        --resource-group "$RESOURCE_GROUP" \
        --settings \
            ASPNETCORE_ENVIRONMENT="Production" \
            WEBSITE_RUN_FROM_PACKAGE="1" \
            CORS_ORIGINS="https://${FRONTEND_APP_NAME}.azurewebsites.net" \
        --output none
    
    # Enable HTTPS only
    az webapp update \
        --name "$BACKEND_APP_NAME" \
        --resource-group "$RESOURCE_GROUP" \
        --https-only true \
        --output none
    
    echo -e "${GREEN}✓ Backend App Service created${NC}"
else
    echo -e "${GREEN}✓ Backend app service exists${NC}"
fi

# Clean previous build
if [ -d "$OUTPUT_PATH" ]; then
    echo -e "${YELLOW}Cleaning previous build...${NC}"
    rm -rf "$OUTPUT_PATH"
fi

# Build and publish the project
echo -e "${YELLOW}Building .NET project...${NC}"
cd "$BACKEND_PATH"

dotnet restore
echo -e "${GREEN}✓ NuGet packages restored${NC}"

dotnet build --configuration Release --no-restore
echo -e "${GREEN}✓ Build completed${NC}"

echo -e "${YELLOW}Publishing project...${NC}"
dotnet publish \
    --configuration Release \
    --output "$OUTPUT_PATH" \
    --no-build \
    /p:PublishTrimmed=false

echo -e "${GREEN}✓ Publish completed${NC}"

# Create deployment package
echo -e "${YELLOW}Creating deployment package...${NC}"
cd "$OUTPUT_PATH"
ZIP_FILE="$BACKEND_PATH/backend-deploy.zip"

if [ -f "$ZIP_FILE" ]; then
    rm "$ZIP_FILE"
fi

zip -r "$ZIP_FILE" . > /dev/null
echo -e "${GREEN}✓ Deployment package created${NC}"

# Deploy to Azure
echo -e "${YELLOW}Deploying to Azure App Service...${NC}"
az webapp deploy \
    --resource-group "$RESOURCE_GROUP" \
    --name "$BACKEND_APP_NAME" \
    --src-path "$ZIP_FILE" \
    --type zip \
    --async false

echo -e "${GREEN}✓ Backend deployed successfully${NC}"

# Update CORS settings after deployment
echo -e "${YELLOW}Configuring CORS settings...${NC}"
FRONTEND_APP_NAME="${FRONTEND_APP_NAME:-}"
if [ -n "$FRONTEND_APP_NAME" ]; then
    FRONTEND_URL="https://${FRONTEND_APP_NAME}.azurewebsites.net"
    az webapp config appsettings set \
        --name "$BACKEND_APP_NAME" \
        --resource-group "$RESOURCE_GROUP" \
        --settings CORS_ORIGINS="$FRONTEND_URL" \
        --output none
    echo -e "${GREEN}✓ CORS configured for: $FRONTEND_URL${NC}"
else
    echo -e "${YELLOW}⚠️  FRONTEND_APP_NAME not set, skipping CORS configuration${NC}"
fi

# Get the app URL
APP_URL="https://${BACKEND_APP_NAME}.azurewebsites.net"
echo ""
echo -e "${GREEN}Backend API URL: $APP_URL${NC}"
echo -e "${GREEN}Swagger UI: $APP_URL/swagger${NC}"

# Cleanup
echo -e "${YELLOW}Cleaning up temporary files...${NC}"
rm -f "$ZIP_FILE"
rm -rf "$OUTPUT_PATH"
echo -e "${GREEN}✓ Cleanup completed${NC}"

echo ""
echo -e "${GREEN}================================${NC}"
echo -e "${GREEN}Backend Deployment Complete!${NC}"
echo -e "${GREEN}================================${NC}"

