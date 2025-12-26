# Script Windows mejorado con soporte para troubleshooting
# Construye el proyecto y ejecuta búsqueda, con manejo inteligente de errores

param(
    [string]$SearchQuery = "calculo",
    [string]$ImageName = "opac-univalle-scraper",
    [bool]$UseAlpine = $false,
    [bool]$SkipBuild = $false
)

# Colores
$Green = [ConsoleColor]::Green
$Yellow = [ConsoleColor]::Yellow
$Red = [ConsoleColor]::Red
$Cyan = [ConsoleColor]::Cyan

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

function Write-Title {
    param([string]$Message)
    Write-Host "╔" + ("="*60) + "╗" -ForegroundColor $Cyan
    Write-Host "║ $($Message.PadRight(60)) ║" -ForegroundColor $Cyan
    Write-Host "╚" + ("="*60) + "╝" -ForegroundColor $Cyan
}

function Test-Requirements {
    Write-Step "Verificando requisitos..."
    
    $docker_ok = $false
    
    try {
        $docker_version = docker --version
        Write-Info "Docker: $docker_version"
        $docker_ok = $true
    } catch {
        Write-Error "Docker no encontrado o no funciona"
        Write-Host "Descarga Docker Desktop desde: https://www.docker.com/products/docker-desktop"
        return $false
    }
    
    return $docker_ok
}

function Clean-Docker {
    Write-Step "Limpiando recursos Docker viejos..."
    
    try {
        docker system prune -f --volumes | Out-Null
        Write-Info "Docker limpiado"
        return $true
    } catch {
        Write-Error "Error limpiando Docker"
        return $false
    }
}

function Build-Image {
    param([bool]$UseAlpine)
    
    $dockerfile = if ($UseAlpine) { "Dockerfile.alpine" } else { "Dockerfile" }
    $variant = if ($UseAlpine) { "Alpine" } else { "Standard" }
    
    Write-Step "Construyendo imagen Docker ($variant)..."
    Write-Host "Dockerfile: $dockerfile" -ForegroundColor $Cyan
    
    try {
        $output = docker build -f $dockerfile -t "$ImageName`:latest" . 2>&1
        
        # Check if build was successful
        if ($LASTEXITCODE -eq 0) {
            Write-Info "Imagen construida exitosamente"
            return $true
        } else {
            Write-Error "Error en construcción de imagen"
            
            # Mostrar últimas líneas de error
            Write-Host "`nÚltimas líneas del error:" -ForegroundColor $Red
            $output | Select-Object -Last 20 | ForEach-Object { Write-Host "  $_" }
            
            # Ofrecer ayuda
            Write-Host "`nTroubleshooting:" -ForegroundColor $Yellow
            Write-Host "1. Intenta con versión Alpine: .\build-and-run.ps1 -UseAlpine `$true"
            Write-Host "2. Limpia Docker: docker system prune -a --volumes"
            Write-Host "3. Ver detalles: DOCKER_TROUBLESHOOTING.md"
            
            return $false
        }
    } catch {
        Write-Error "Excepción durante build: $_"
        return $false
    }
}

function Run-Scraper {
    param(
        [string]$Query,
        [string]$Image
    )
    
    $OutputDir = "$(Get-Location)/data"
    
    Write-Step "Ejecutando búsqueda: $Query"
    Write-Host "Directorio de salida: $OutputDir" -ForegroundColor $Cyan
    
    # Crear directorio si no existe
    if (!(Test-Path -Path $OutputDir)) {
        New-Item -ItemType Directory -Path $OutputDir | Out-Null
    }
    
    try {
        $AbsOutputDir = (Resolve-Path $OutputDir).Path
        
        docker run --rm `
            -e "SEARCH_QUERY=$Query" `
            -v "$AbsOutputDir`:/data" `
            "$Image`:latest"
        
        if ($LASTEXITCODE -eq 0) {
            Write-Info "Búsqueda completada"
            return $true
        } else {
            Write-Error "Error en búsqueda"
            return $false
        }
    } catch {
        Write-Error "Excepción durante ejecución: $_"
        return $false
    }
}

function Show-Results {
    $ResultFile = "$(Get-Location)/data/results.json"
    
    if (Test-Path $ResultFile) {
        Write-Title "RESULTADOS"
        
        try {
            $results = Get-Content $ResultFile | ConvertFrom-Json
            
            Write-Host "Estado: $($results.status)" -ForegroundColor $Green
            Write-Host "Búsqueda: $($results.query)"
            Write-Host "Total de resultados: $($results.total_results)"
            Write-Host "Páginas scrapeadas: $($results.pages_scraped)"
            Write-Host "Timestamp: $($results.timestamp)"
            
            if ($results.results.Count -gt 0) {
                Write-Host "`nPrimeros 3 resultados:" -ForegroundColor $Yellow
                
                $results.results | Select-Object -First 3 | ForEach-Object {
                    Write-Host "`n  Título: $($_.title)"
                    Write-Host "  Autores: $($_.authors)"
                    Write-Host "  Año: $($_.year)"
                    Write-Host "  ISBN: $($_.isbn)"
                    Write-Host "  Ejemplares: $($_.copies)"
                }
            }
            
            Write-Host "`nArchivo completo: $ResultFile" -ForegroundColor $Cyan
        } catch {
            Write-Error "Error leyendo resultados: $_"
        }
    } else {
        Write-Error "Archivo de resultados no encontrado"
    }
}

# Main execution
Write-Title "OPAC UNIVALLE SCRAPER - Windows Build"

Write-Host "Parámetros:" -ForegroundColor $Cyan
Write-Host "  Búsqueda: $SearchQuery"
Write-Host "  Alpine: $UseAlpine"
Write-Host "  Skip Build: $SkipBuild"
Write-Host ""

# Verificar requisitos
if (!(Test-Requirements)) {
    exit 1
}

# Limpiar (opcional)
# Clean-Docker

# Construir imagen (si no se salta)
if (!$SkipBuild) {
    if (!(Build-Image -UseAlpine $UseAlpine)) {
        Write-Error "No se pudo construir la imagen"
        Write-Host "`nOpciones:" -ForegroundColor $Yellow
        Write-Host "1. Intenta limpiando: docker system prune -a --volumes"
        Write-Host "2. Intenta con Alpine: .\build-and-run.ps1 -SearchQuery '$SearchQuery' -UseAlpine `$true"
        Write-Host "3. Ve DOCKER_TROUBLESHOOTING.md para más opciones"
        exit 1
    }
} else {
    Write-Info "Build saltado (flag -SkipBuild)"
}

# Ejecutar scraper
if (!(Run-Scraper -Query $SearchQuery -Image $ImageName)) {
    Write-Error "Error ejecutando scraper"
    exit 1
}

# Mostrar resultados
Show-Results

Write-Info "Script completado exitosamente!"
Write-Host ""
Write-Host "Próximos pasos:" -ForegroundColor $Yellow
Write-Host "  • Ver documentación: README.md"
Write-Host "  • Otra búsqueda: .\build-and-run.ps1 -SearchQuery 'término'"
Write-Host "  • Integración n8n: ADVANCED_N8N_INTEGRATION.md"
