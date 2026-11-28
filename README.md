# OnlineStore.LocalEnvironment

## Setup Local Environment

### Prerequisites
- Docker Desktop installed and running
- A GitHub account with read access to the private `store-engine` container packages
- A classic GitHub PAT with only the `read:packages` scope (authorize it for SSO if required)
- PowerShell (Windows) or Bash (Linux/Mac)
- Access to GitHub Container Registry: `ghcr.io/store-engine`

### Quick Start

#### Option 1: Using GitHub Container Registry (Recommended)

1. **Start Docker Desktop**

2. **Optionally set the GitHub username**:
   ```powershell
   $env:GITHUB_USERNAME = '<github-username>'
   ```

3. **Run the startup script**. It securely prompts for a classic PAT with `read:packages`
   when `$env:CR_PAT` is not already set:
   ```powershell
   .\start-with-ghcr.ps1
   ```

   **Additional options**:
   ```powershell
   # Stop all containers
   .\start-with-ghcr.ps1 -Down
   
   # Build and start
   .\start-with-ghcr.ps1 -Build
   ```

Never put `CR_PAT` or any GitHub token in `.env`, YAML, Markdown, or source control.
For SSO-enabled organizations, open the token in Developer settings and authorize
`store-engine` before using it.

#### Option 2: Building Locally

If you want to build images locally from source:

1. **Clone all service repositories**:
   - OnlineStore.AuthService
   - OnlineStore.ProductService
   - OnlineStore.ManagerService
   - OnlineStore.OrderService
   - OnlineStore.Gateway
   - OnlineStore.UI
   - OnlineStore.LocalEnvironment

2. **Ensure folder structure**:
   ```
   OnlineStore/
   ├── OnlineStore.AuthService/
   ├── OnlineStore.ProductService/
   ├── OnlineStore.ManagerService/
   ├── OnlineStore.OrderService/
   ├── OnlineStore.Gateway/
   ├── OnlineStore.UI/
   └── OnlineStore.LocalEnvironment/
   ```

3. **Run the build script**:
   ```powershell
   .\run_all.ps1
   ```

### Service URLs

Once started, access your services at:

| Service | URL |
|---------|-----|
| UI | http://localhost:8080 |
| API Gateway | http://localhost:5000 |
| Auth Service | http://localhost:5001 |
| Product Service | http://localhost:5002 |
| Manager Service | http://localhost:5003 |
| Order Service | http://localhost:5004 |
| Kafdrop (Kafka UI) | http://localhost:9000 |
| PostgreSQL | localhost:5432 |
| Redis | localhost:6379 |

### Kubernetes Deployment

For Kubernetes deployment using **kubectl**:
```bash
cd k8s
./deploy.sh
```

For **Helm** deployment (recommended for production):
```powershell
.\helm-deploy.ps1 -DockerRegistry ghcr.io/store-engine
```

See [HELM-MIGRATION-GUIDE.md](HELM-MIGRATION-GUIDE.md) for detailed Helm instructions.

### Configuration

#### Hosts File Configuration

For running services from Visual Studio, add this to your hosts file:
```
127.0.0.1 kafka
```

**Windows**: `C:\Windows\System32\drivers\etc\hosts`  
**Linux/Mac**: `/etc/hosts`

#### Environment Variables

Key environment variables are set in `docker-compose.yml`. To customize:

1. Copy `.env.template` to `.env`
2. Update values as needed
3. Docker Compose will automatically use `.env` file

### Troubleshooting

#### GHCR Authentication Issues
```powershell
# Verify that the classic PAT has read:packages, package access, and SSO authorization.
# Re-enter the token when prompted.
.\start-with-ghcr.ps1
```

Legacy ACR rollback remains available with `start-with-acr.ps1` while the old ACR
images and credentials are retained. Do not use it unless rollback is explicitly
approved.

#### Container Logs
```powershell
# View all logs
docker-compose logs -f

# View specific service logs
docker-compose logs -f onlinestore.auth-service
```

#### Reset Everything
```powershell
# Stop and remove all containers
docker-compose down

# Remove volumes (WARNING: deletes data!)
docker-compose down -v

# Restart
.\start-with-ghcr.ps1
```

#### SSL Certificate Issues

If you encounter SSL certificate errors with HTTPS endpoints, the services are configured to use HTTP by default in development. Check `docker-compose.yml` and ensure HTTPS ports are commented out or removed.

### Useful Commands

```powershell
# View running containers
docker-compose ps

# Restart a specific service
docker-compose restart onlinestore.auth-service

# Stop all services
docker-compose stop

# Remove stopped containers
docker-compose down

# View resource usage
docker stats

# Execute command in container
docker exec -it onlinestore.authservice.api bash
```

### Development Notes

- Database migrations run automatically on service startup
- Kafka topics are auto-created
- Redis password: `superSecretPSW123`
- PostgreSQL password: `superSecretPSW123`
- **Change default passwords for production deployments!**

### Additional Documentation

- [HELM-MIGRATION-GUIDE.md](HELM-MIGRATION-GUIDE.md) - Migration from kubectl to Helm
- [helm/onlinestore/README.md](helm/onlinestore/README.md) - Helm chart documentation
- [k8s/README.md](k8s/README.md) - Kubernetes deployment guide

If the structure of folders is different, update paths in `run_all.ps1`.
