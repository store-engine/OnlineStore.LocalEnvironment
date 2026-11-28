param(
    [switch]$Build,
    [switch]$Down,
    [string]$GitHubUsername = $env:GITHUB_USERNAME
)

$ErrorActionPreference = 'Stop'
$registry = 'ghcr.io'
$env:DOCKER_REGISTRY = "$registry/store-engine"

Write-Host "OnlineStore Docker Compose with GHCR Authentication" -ForegroundColor Blue

$previousErrorActionPreference = $ErrorActionPreference
try {
    $ErrorActionPreference = 'Continue'
    docker info 2>$null | Out-Null
    $dockerExitCode = $LASTEXITCODE
}
finally {
    $ErrorActionPreference = $previousErrorActionPreference
}

if ($dockerExitCode -ne 0) {
    throw "Docker is not running. Start Docker Desktop and retry."
}

if ($Down) {
    Write-Host "Stopping and removing containers..." -ForegroundColor Yellow
    docker-compose down
    exit $LASTEXITCODE
}

if ([string]::IsNullOrWhiteSpace($GitHubUsername)) {
    $GitHubUsername = Read-Host "GitHub username with read access to store-engine packages"
}

$token = $env:CR_PAT
$secureToken = $null
$ptr = [IntPtr]::Zero

if ([string]::IsNullOrWhiteSpace($token)) {
    $secureToken = Read-Host "GitHub classic PAT with read:packages" -AsSecureString
    $ptr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secureToken)
    try {
        $token = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($ptr)
    }
    finally {
        [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ptr)
    }
}

if ([string]::IsNullOrWhiteSpace($token)) {
    throw "A GitHub classic PAT with read:packages is required."
}

Write-Host "Logging in to $registry..." -ForegroundColor Yellow
$token | docker login $registry --username $GitHubUsername --password-stdin *> $null
if ($LASTEXITCODE -ne 0) {
    throw "GHCR login failed. Verify the username, token, package access, and SSO authorization."
}

$token = $null
if ($secureToken) {
    $secureToken.Dispose()
}

Write-Host "Using registry: $env:DOCKER_REGISTRY" -ForegroundColor Cyan
if ($Build) {
    Write-Host "Building and starting containers..." -ForegroundColor Yellow
    docker-compose up -d --build
}
else {
    Write-Host "Starting containers..." -ForegroundColor Yellow
    docker-compose up -d
}

if ($LASTEXITCODE -ne 0) {
    throw "Docker Compose failed. Check logs with: docker-compose logs"
}

docker-compose ps
Write-Host "UI: http://localhost:8080" -ForegroundColor Green
Write-Host "Gateway: http://localhost:5000/gateway/graphql" -ForegroundColor Green
