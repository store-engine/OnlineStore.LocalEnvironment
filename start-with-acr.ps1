# Script to run docker-compose with Azure Container Registry authentication
param(
    [string]$RegistryName = "onlinestorecr",
    [switch]$Build,
    [switch]$Down
)

Write-Host "🚀 OnlineStore Docker Compose with ACR Authentication" -ForegroundColor Blue
Write-Host ""

# Check if Docker is running
$dockerRunning = docker info 2>$null
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Docker is not running. Please start Docker Desktop." -ForegroundColor Red
    exit 1
}

# Check if Azure CLI is installed
if (-not (Get-Command "az" -ErrorAction SilentlyContinue)) {
    Write-Host "❌ Azure CLI is not installed." -ForegroundColor Red
    Write-Host "Please install from: https://docs.microsoft.com/cli/azure/install-azure-cli"
    exit 1
}

# Set Docker registry environment variable
$env:DOCKER_REGISTRY = "$RegistryName.azurecr.io"
Write-Host "📦 Using Docker Registry: $env:DOCKER_REGISTRY" -ForegroundColor Cyan

# Login to Azure Container Registry using access token
Write-Host "🔐 Logging in to Azure Container Registry..." -ForegroundColor Yellow

# Get access token and login to Docker
$token = az acr login --name $RegistryName --expose-token --output tsv --query accessToken
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Failed to get ACR access token. Please run 'az login' first." -ForegroundColor Red
    exit 1
}

# Login to Docker using the token
$token | docker login $env:DOCKER_REGISTRY -u 00000000-0000-0000-0000-000000000000 --password-stdin | Out-Null

if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Failed to login to Docker with ACR credentials." -ForegroundColor Red
    exit 1
}

Write-Host "✅ Successfully logged in to ACR" -ForegroundColor Green
Write-Host ""

# Handle different operations
if ($Down) {
    Write-Host "🛑 Stopping and removing containers..." -ForegroundColor Yellow
    docker-compose down
    exit 0
}

if ($Build) {
    Write-Host "🔨 Building and starting containers..." -ForegroundColor Yellow
    docker-compose up -d --build
} else {
    Write-Host "🚀 Starting containers..." -ForegroundColor Yellow
    docker-compose up -d
}

if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "✅ Containers started successfully!" -ForegroundColor Green
    Write-Host ""
    Write-Host "📊 Container Status:" -ForegroundColor Cyan
    docker-compose ps
    Write-Host ""
    Write-Host "🌐 Access URLs:" -ForegroundColor Cyan
    Write-Host "   UI:              http://localhost:8080" -ForegroundColor White
    Write-Host "   API Gateway:     http://localhost:5000" -ForegroundColor White
    Write-Host "   Auth Service:    http://localhost:5001" -ForegroundColor White
    Write-Host "   Product Service: http://localhost:5002" -ForegroundColor White
    Write-Host "   Manager Service: http://localhost:5003" -ForegroundColor White
    Write-Host "   Order Service:   http://localhost:5004" -ForegroundColor White
    Write-Host "   Kafdrop:         http://localhost:9000" -ForegroundColor White
    Write-Host "   PostgreSQL:      localhost:5432" -ForegroundColor White
    Write-Host "   Redis:           localhost:6379" -ForegroundColor White
    Write-Host ""
    Write-Host "📋 Useful Commands:" -ForegroundColor Cyan
    Write-Host "   View logs:       docker-compose logs -f [service-name]" -ForegroundColor White
    Write-Host "   Stop all:        .\start-with-acr.ps1 -Down" -ForegroundColor White
    Write-Host "   Restart:         docker-compose restart [service-name]" -ForegroundColor White
} else {
    Write-Host ""
    Write-Host "❌ Failed to start containers" -ForegroundColor Red
    Write-Host ""
    Write-Host "🔍 Troubleshooting:" -ForegroundColor Yellow
    Write-Host "   1. Check if images exist: az acr repository list --name $RegistryName" -ForegroundColor White
    Write-Host "   2. Verify authentication: az acr login --name $RegistryName" -ForegroundColor White
    Write-Host "   3. Check logs: docker-compose logs" -ForegroundColor White
    exit 1
}
