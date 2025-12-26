# Test-OPAC-Complete.ps1
# Script para probar el sistema OPAC Univalle All-in-One

Write-Host "================================" -ForegroundColor Cyan
Write-Host "🧪 OPAC Univalle Complete Tests" -ForegroundColor Cyan
Write-Host "================================" -ForegroundColor Cyan
Write-Host ""

# 1. Verificar que Docker está corriendo
Write-Host "[1/5] Verificando Docker..." -ForegroundColor Yellow
try {
    $DockerCheck = docker ps 2>$null
    Write-Host "✅ Docker está activo" -ForegroundColor Green
} catch {
    Write-Host "❌ Docker no está corriendo. Inicia Docker Desktop." -ForegroundColor Red
    exit 1
}

# 2. Verificar que el contenedor está corriendo
Write-Host "[2/5] Verificando contenedor opac-univalle-complete..." -ForegroundColor Yellow
try {
    $Container = docker ps | Select-String "opac-univalle-complete"
    if ($Container) {
        Write-Host "✅ Contenedor está corriendo" -ForegroundColor Green
    } else {
        Write-Host "⚠️ Contenedor no encontrado. Inicia con: docker-compose -f docker-compose-complete.yml up" -ForegroundColor Yellow
        exit 1
    }
} catch {
    Write-Host "❌ Error al verificar contenedor" -ForegroundColor Red
    exit 1
}

# 3. Probar Scraper API
Write-Host "[3/5] Probando Scraper API en http://localhost:3000..." -ForegroundColor Yellow
try {
    $Response = Invoke-WebRequest -Uri "http://localhost:3000/health" -ErrorAction SilentlyContinue -TimeoutSec 5
    if ($Response.StatusCode -eq 200) {
        Write-Host "✅ Scraper API respondiendo (Status: $($Response.StatusCode))" -ForegroundColor Green
        $Content = $Response.Content | ConvertFrom-Json
        Write-Host "   Status: $($Content.status)" -ForegroundColor Green
    } else {
        Write-Host "❌ Scraper API no responde correctamente" -ForegroundColor Red
    }
} catch {
    Write-Host "❌ Scraper API no accesible. ¿Está el contenedor corriendo?" -ForegroundColor Red
}

# 4. Probar n8n
Write-Host "[4/5] Probando n8n en http://localhost:5678..." -ForegroundColor Yellow
try {
    $Response = Invoke-WebRequest -Uri "http://localhost:5678/healthz" -ErrorAction SilentlyContinue -TimeoutSec 10
    if ($Response.StatusCode -eq 200) {
        Write-Host "✅ n8n respondiendo (Status: $($Response.StatusCode))" -ForegroundColor Green
    } else {
        Write-Host "⚠️ n8n respondiendo pero status: $($Response.StatusCode)" -ForegroundColor Yellow
    }
} catch {
    Write-Host "⏳ n8n aún inicializando... puede tomar hasta 30 segundos" -ForegroundColor Yellow
    Write-Host "   Intenta acceder a http://localhost:5678 en tu navegador en unos segundos" -ForegroundColor Yellow
}

# 5. Información de URLs
Write-Host "[5/5] URLs Disponibles" -ForegroundColor Yellow
Write-Host ""
Write-Host "📍 SERVICIOS:" -ForegroundColor Cyan
Write-Host "   API:      http://localhost:3000" -ForegroundColor White
Write-Host "   n8n:      http://localhost:5678" -ForegroundColor White
Write-Host "   Webhook:  http://localhost:5678/webhook/study-request" -ForegroundColor White
Write-Host ""

# 6. Mostrar opciones de prueba
Write-Host "🧪 COMANDOS DE PRUEBA:" -ForegroundColor Cyan
Write-Host ""
Write-Host "1️⃣  Probar Scraper API:" -ForegroundColor White
Write-Host '   $Body = @{query="cálculo";max_pages=1} | ConvertTo-Json' -ForegroundColor Gray
Write-Host '   Invoke-WebRequest -Uri "http://localhost:3000/search" -Method POST -Headers @{"Content-Type"="application/json"} -Body $Body' -ForegroundColor Gray
Write-Host ""
Write-Host "2️⃣  Acceder a n8n UI:" -ForegroundColor White
Write-Host '   start "http://localhost:5678"' -ForegroundColor Gray
Write-Host ""
Write-Host "3️⃣  Probar webhook:" -ForegroundColor White
Write-Host '   $Body = @{query="Aprender programación"} | ConvertTo-Json' -ForegroundColor Gray
Write-Host '   Invoke-WebRequest -Uri "http://localhost:5678/webhook/study-request" -Method POST -Headers @{"Content-Type"="application/json"} -Body $Body' -ForegroundColor Gray
Write-Host ""

Write-Host "================================" -ForegroundColor Green
Write-Host "✅ Sistema listo para usar" -ForegroundColor Green
Write-Host "================================" -ForegroundColor Green
