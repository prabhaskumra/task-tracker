#!/bin/bash

################################################################################
# Master Deployment Script
# Orchestrates deployment of both backend and frontend
################################################################################

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}================================${NC}"
echo -e "${BLUE}Task Tracker - Full Deployment${NC}"
echo -e "${BLUE}================================${NC}"
echo ""

# Get script directory
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

# Load environment variables from .env if it exists
ENV_FILE="$SCRIPT_DIR/.env"
if [ -f "$ENV_FILE" ]; then
    echo -e "${YELLOW}Loading configuration from .env file...${NC}"
    set -a
    source "$ENV_FILE"
    set +a
    echo -e "${GREEN}✓ Configuration loaded${NC}"
    echo ""
fi

# Validate required environment variables
REQUIRED_VARS=("RESOURCE_GROUP" "BACKEND_APP_NAME" "FRONTEND_APP_NAME")
MISSING_VARS=()

for var in "${REQUIRED_VARS[@]}"; do
    if [ -z "${!var}" ]; then
        MISSING_VARS+=("$var")
    fi
done

if [ ${#MISSING_VARS[@]} -ne 0 ]; then
    echo -e "${RED}Error: Required environment variables not set:${NC}"
    for var in "${MISSING_VARS[@]}"; do
        echo "  - $var"
    done
    echo ""
    echo "Either set them in your environment or create a .env file in the deployment directory."
    echo "See .env.example for reference."
    exit 1
fi

echo "Deployment Configuration:"
echo "  Resource Group: $RESOURCE_GROUP"
echo "  Backend App: $BACKEND_APP_NAME"
echo "  Frontend App: $FRONTEND_APP_NAME"
echo ""

# Verify Azure login
echo -e "${YELLOW}Verifying Azure login...${NC}"
if ! az account show &> /dev/null; then
    echo -e "${RED}Not logged in to Azure. Please run 'az login'${NC}"
    exit 1
fi
SUBSCRIPTION_ID=$(az account show --query id -o tsv)
echo -e "${GREEN}✓ Logged in to Azure (Subscription: $SUBSCRIPTION_ID)${NC}"
echo ""

# Confirm deployment
if [ "${SKIP_CONFIRMATION:-false}" != "true" ]; then
    echo -e "${YELLOW}You are about to deploy to:${NC}"
    echo "  Backend: https://${BACKEND_APP_NAME}.azurewebsites.net"
    echo "  Frontend: https://${FRONTEND_APP_NAME}.azurewebsites.net"
    echo ""
    read -p "Continue with deployment? (y/N) " -n 1 -r
    echo ""
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo -e "${YELLOW}Deployment cancelled.${NC}"
        exit 0
    fi
    echo ""
fi

# Deploy backend
echo -e "${BLUE}Step 1/2: Deploying Backend API${NC}"
echo -e "${BLUE}================================${NC}"
if bash "$SCRIPT_DIR/deploy-backend.sh"; then
    echo -e "${GREEN}✓ Backend deployment successful${NC}"
    echo ""
else
    echo -e "${RED}✗ Backend deployment failed${NC}"
    echo -e "${RED}Stopping deployment process.${NC}"
    exit 1
fi

# Deploy frontend
echo -e "${BLUE}Step 2/2: Deploying Frontend Web App${NC}"
echo -e "${BLUE}================================${NC}"
if bash "$SCRIPT_DIR/deploy-frontend.sh"; then
    echo -e "${GREEN}✓ Frontend deployment successful${NC}"
    echo ""
else
    echo -e "${RED}✗ Frontend deployment failed${NC}"
    echo -e "${RED}Backend was deployed, but frontend failed.${NC}"
    exit 1
fi

# Deployment summary
echo ""
echo -e "${GREEN}================================${NC}"
echo -e "${GREEN}🎉 Deployment Complete!${NC}"
echo -e "${GREEN}================================${NC}"
echo ""
echo "Your application is now live:"
echo ""
echo -e "${BLUE}Backend API:${NC}"
echo "  URL: https://${BACKEND_APP_NAME}.azurewebsites.net"
echo "  Swagger: https://${BACKEND_APP_NAME}.azurewebsites.net/swagger"
echo ""
echo -e "${BLUE}Frontend Web:${NC}"
echo "  URL: https://${FRONTEND_APP_NAME}.azurewebsites.net"
echo ""
echo -e "${YELLOW}Note:${NC} It may take a few minutes for the apps to fully start up."
echo "You can monitor the deployment in the Azure Portal."
echo ""

