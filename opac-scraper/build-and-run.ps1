# PowerShell script para construir y ejecutar en Windows
# Usage: .\build-and-run.ps1 -SearchQuery "calculo" -MaxPages 3

param(
    [string]$SearchQuery = "calculo",
    [int]$MaxPages = 3,
    [bool]$Headless = $true,
    [string]$N8nWebhookUrl = ""
)

# Colores
$Green = [ConsoleColor]::Green
$Yellow = [ConsoleColor]::Yellow
$Red = [ConsoleColor]::Red

function Write-Info {
    param([string]$Message)
    Write-Host "✓ $Message" -ForegroundColor $Green
}

function Write-Step {
    param([string]$Message)
    Write-Host "→ $Message" -ForegroundColor $Yellow
}

function Write-Error {
    param([string]$Message)
    Write-Host "✗ $Message" -ForegroundColor $Red
}

$OutputDir = ".\data"
$HeadlessStr = if ($Headless) { "true" } else { "false" }

Write-Host "=== OPAC Univalle Scraper ===" -ForegroundColor $Green
Write-Step "Búsqueda: $SearchQuery"
Write-Step "Máximo de páginas: $MaxPages"
Write-Step "Modo headless: $HeadlessStr"

# Crear directorio de datos
if (!(Test-Path -Path $OutputDir)) {
    New-Item -ItemType Directory -Path $OutputDir | Out-Null
}

# Construir imagen
Write-Step "Construyendo imagen Docker..."
docker build -t opac-univalle-scraper:latest . | Out-Null

if ($LASTEXITCODE -ne 0) {
    Write-Error "Error construyendo imagen"
    exit 1
}

Write-Info "Imagen construida"

# Construir comando docker run
$env_args = @(
    "-e", "SEARCH_QUERY=$SearchQuery",
    "-e", "MAX_PAGES=$MaxPages",
    "-e", "HEADLESS=$HeadlessStr"
)

if ($N8nWebhookUrl) {
    $env_args += @("-e", "N8N_WEBHOOK_URL=$N8nWebhookUrl")
}

# Obtener ruta absoluta
$AbsOutputDir = (Resolve-Path $OutputDir).Path

# Ejecutar container
Write-Step "Ejecutando scraper..."
& docker run --rm `
    @env_args `
    -v "${AbsOutputDir}:/data" `
    opac-univalle-scraper:latest

if ($LASTEXITCODE -ne 0) {
    Write-Error "Error en scraper"
    exit 1
}

Write-Info "Scraper completado"

# Mostrar resultados
$ResultFile = Join-Path $OutputDir "results.json"
if (Test-Path $ResultFile) {
    Write-Host "=== RESULTADOS ===" -ForegroundColor $Green
    
    $results = Get-Content $ResultFile | ConvertFrom-Json
    Write-Host "Estado: $($results.status)"
    Write-Host "Total de resultados: $($results.total_results)"
    Write-Host "Páginas scrapeadas: $($results.pages_scraped)"
    
    Write-Host ""
    Write-Host "Primeros 3 resultados:" -ForegroundColor $Yellow
    $results.results | Select-Object -First 3 | Format-Table -AutoSize
    
    Write-Info "Ver completo: $ResultFile"
} else {
    Write-Error "No se generó archivo de resultados"
    exit 1
}
