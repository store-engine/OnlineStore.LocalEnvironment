$ErrorActionPreference = 'Stop'

dotnet publish ../OnlineStore.AuthService/app/OnlineStore.AuthService.Api/OnlineStore.AuthService.Api.csproj --output ./services/auth-service
docker build -f ./Dockerfiles/Dockerfile_auth_service -t estore.auth-service:latest .

dotnet publish ../OnlineStore.ProductService/OnlineStore.ProductService/OnlineStore.ProductService.Api/OnlineStore.ProductService.Api.csproj --output ./services/product-service
docker build -f ./Dockerfiles/Dockerfile_product_service -t estore.product-service:latest .

dotnet publish ../OnlineStore.ManagerService/OnlineStore.ManagerService/OnlineStore.ManagerService.Api/OnlineStore.ManagerService.Api.csproj --output ./services/manager-service
docker build -f ./Dockerfiles/Dockerfile_manager_service -t estore.manager-service:latest .

dotnet publish ../OnlineStore.Gateway/app/OnlineStore.Gateway.Api/OnlineStore.Gateway.Api.csproj --output ./services/gateway-service
docker build -f ./Dockerfiles/Dockerfile_gateway_service -t estore.gateway-service:latest .

docker-compose up -d