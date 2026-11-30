#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# Azure Container Apps Deployment Script - Static Blog (Nginx)
# ==============================================================================
# Override any variable via environment before running, e.g.:
#   ACR_NAME="myuniqueacr123" LOCATION="eastus" ./run.sh
# ==============================================================================

RESOURCE_GROUP="${RESOURCE_GROUP:-rg-azure-blog-lab}"
LOCATION="${LOCATION:-chilecentral}"
ACR_NAME="${ACR_NAME:-azureblogacr01}" # Must be globally unique (alphanumeric, 5-50 chars)
IMAGE_NAME="${IMAGE_NAME:-azure-blog-app}"
ENV_NAME="${ENV_NAME:-azure-blog-env}"
APP_NAME="${APP_NAME:-azure-blog-app}"

# 1. Build local Docker image
docker build -t "${IMAGE_NAME}:latest" .

# Optional: test locally before pushing to Azure
# docker run --rm -d -p 8080:80 --name "${IMAGE_NAME}-local" "${IMAGE_NAME}:latest"

# 2. Authenticate to Azure (skips prompt if already logged in)
if ! az account show >/dev/null 2>&1; then
  az login
fi

# Ensure the Container Apps CLI extension is installed
az extension add --name containerapp --upgrade --only-show-errors

# 3. Create Resource Group
az group create \
  --name "$RESOURCE_GROUP" \
  --location "$LOCATION"

# Optional: list allowed locations for the current subscription policies
# az policy assignment list \
#   --query "[?contains(displayName, 'region') || contains(displayName, 'location')].parameters.listOfAllowedLocations.value" \
#   -o json

# 4. Create Azure Container Registry (with admin enabled for Container Apps pull)
az acr create \
  --resource-group "$RESOURCE_GROUP" \
  --name "$ACR_NAME" \
  --sku Basic \
  --location "$LOCATION" \
  --admin-enabled true

# 5. Authenticate Docker to ACR, tag, and push the image
az acr login --name "$ACR_NAME"
docker tag "${IMAGE_NAME}:latest" "${ACR_NAME}.azurecr.io/${IMAGE_NAME}:latest"
docker push "${ACR_NAME}.azurecr.io/${IMAGE_NAME}:latest"

# 6. Retrieve ACR credentials dynamically (never hardcode secrets)
ACR_USERNAME="$(az acr credential show --name "$ACR_NAME" --query "username" -o tsv)"
ACR_PASSWORD="$(az acr credential show --name "$ACR_NAME" --query "passwords[0].value" -o tsv)"

# 7. Create Container Apps Environment
az containerapp env create \
  --name "$ENV_NAME" \
  --resource-group "$RESOURCE_GROUP" \
  --location "$LOCATION"

# 8. Deploy Container App with external ingress on port 80
az containerapp create \
  --name "$APP_NAME" \
  --resource-group "$RESOURCE_GROUP" \
  --image "${ACR_NAME}.azurecr.io/${IMAGE_NAME}:latest" \
  --environment "$ENV_NAME" \
  --target-port 80 \
  --ingress external \
  --registry-server "${ACR_NAME}.azurecr.io" \
  --registry-username "$ACR_USERNAME" \
  --registry-password "$ACR_PASSWORD"
