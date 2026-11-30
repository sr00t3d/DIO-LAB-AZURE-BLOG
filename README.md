# DIO Lab — Static Blog on Azure Container Apps

Containerized static blog served with Nginx (`nginx:alpine`) and deployed to **Azure Container Apps** via **Azure Container Registry (ACR)**.

## Structure

- `Dockerfile` — Builds the `nginx:alpine` image serving `Blog/html`.
- `Blog/html/index.html` — Static blog page.
- `run.sh` — End-to-end build, ACR push, and Azure Container Apps deployment script.

## Usage

```bash
chmod +x run.sh
ACR_NAME="myuniqueacr123" ./run.sh
```

### Environment Variables (optional)

| Variable | Default | Description |
|---|---|---|
| `RESOURCE_GROUP` | `rg-azure-blog-lab` | Azure Resource Group name |
| `LOCATION` | `chilecentral` | Azure region |
| `ACR_NAME` | `azureblogacr01` | Globally unique ACR name (alphanumeric) |
| `IMAGE_NAME` | `azure-blog-app` | Docker image name |
| `ENV_NAME` | `azure-blog-env` | Container Apps environment name |
| `APP_NAME` | `azure-blog-app` | Container App name |

## Screenshots

### Container Apps Environment Creation
![Container Apps Environment Creation](assets/containerapp-env-create.jpg)

### Container App Deployment
![Container App Deployment](assets/containerapp-create.jpg)

### Live Application
![Live Application](assets/live-app.jpg)
