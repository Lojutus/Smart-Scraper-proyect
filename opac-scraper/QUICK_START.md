# Quick Start Guide - OPAC Univalle Scraper

## 🚀 5 Minutos de Setup

### 1. Verificar requisitos
```bash
node --version      # v18+
npm --version       # v8+
docker --version    # v20.10+
```

### 2. Clonar/descargar el proyecto
```bash
cd opac-scraper
```

### 3. Copiar configuración
```bash
cp .env.example .env
```

### 4. Editar .env
```bash
nano .env  # Cambiar SEARCH_QUERY=calculo
```

## 🐳 Opción A: Usar Docker (Recomendado)

### Construir (versión estable)
```bash
docker build -t opac-univalle-scraper .
```

**Si tienes error en apt-get**: Ver [DOCKER_TROUBLESHOOTING.md](DOCKER_TROUBLESHOOTING.md) o intenta:
```bash
# Opción 1: Limpiar y reintentar
docker system prune -a
docker build -t opac-univalle-scraper .

# Opción 2: Usar versión Alpine (más ligera)
docker build -f Dockerfile.alpine -t opac-univalle-scraper:alpine .
docker run --rm -e SEARCH_QUERY="calculo" -v ./data:/data opac-univalle-scraper:alpine
```

### Ejecutar búsqueda simple
```bash
docker run --rm \
  -e SEARCH_QUERY="calculo" \
  -v ./data:/data \
  opac-univalle-scraper
```

**Resultado**: Ver `./data/results.json`

### Ejecutar con n8n webhook
```bash
docker run --rm \
  -e SEARCH_QUERY="calculo" \
  -e N8N_WEBHOOK_URL="http://localhost:5678/webhook/opac" \
  -v ./data:/data \
  opac-univalle-scraper
```

## 💻 Opción B: Local con Node.js

### Instalar
```bash
npm install
npx playwright install chromium
```

### Ejecutar
```bash
npm start
```

### Modo debug (ver navegador)
```bash
HEADLESS=false npm run dev
```

## 📊 Ver resultados

### JSON completo
```bash
cat ./data/results.json | jq '.'
```

### Solo resumen
```bash
jq '.| {query, status, total_results, pages_scraped}' ./data/results.json
```

### Primeros 3 resultados
```bash
jq '.results[0:3] | .[] | {title, authors, isbn}' ./data/results.json
```

## 🔍 Búsquedas de ejemplo

### Diferentes términos
```bash
for q in "cálculo" "física" "química"; do
  echo "Buscando: $q"
  docker run --rm -e SEARCH_QUERY="$q" -v ./data:/data opac-univalle-scraper
done
```

### Más páginas
```bash
docker run --rm \
  -e SEARCH_QUERY="el" \
  -e MAX_PAGES=5 \
  -v ./data:/data \
  opac-univalle-scraper
```

### Con rate limit más lento
```bash
docker run --rm \
  -e SEARCH_QUERY="test" \
  -e RATE_LIMIT_MS=3000 \
  -v ./data:/data \
  opac-univalle-scraper
```

## 🐛 Troubleshooting rápido

| Problema | Solución |
|----------|----------|
| "No encuentra input" | Aumentar `WAIT_SELECTOR_TIMEOUT` |
| "Timeout esperando resultados" | Aumentar `NAVIGATION_TIMEOUT` |
| "Sin resultados" | Verificar término de búsqueda |
| "Docker error" | `docker logs <container-id>` |
| "Webhook POST falla" | Usar `host.docker.internal` en lugar de `localhost` |

## 📚 Siguientes pasos

1. **Leer README.md** para documentación completa
2. **Ver TECHNICAL_NOTES.md** para detalles técnicos
3. **Revisar example_result.json** para ver estructura de output
4. **Probar con n8n** usando `n8n-workflow-example.json`

## ⚡ Atajos útiles

```bash
# Construir y ejecutar (bash/Linux)
./build-and-run.sh "calculo" 3 true

# Verificar setup
./verify-setup.sh

# Ejecutar batch (Python)
python3 batch_scraper.py

# Ver logs
tail -f ./data/scrape.log

# Limpiar datos
rm -rf ./data/*
```

## 🎯 Caso de uso: Búsqueda en n8n

1. **Crear workflow** en n8n con:
   - HTTP POST webhook trigger
   - Execute Docker container command
   - Process JSON results

2. **Configurar variables**:
   ```
   N8N_WEBHOOK_URL=http://host.docker.internal:5678/webhook/results
   SEARCH_QUERY={{ $json.query }}
   ```

3. **Lanzar búsqueda**:
   ```bash
   curl -X POST http://localhost:5678/webhook/search \
     -H "Content-Type: application/json" \
     -d '{"query":"calculo"}'
   ```

## 📞 Help

```bash
# Ver estructura del proyecto
find . -type f -name "*.md" -o -name "*.js" -o -name "Dockerfile" | head -20

# Ver contenido de .env.example
cat .env.example

# Ver logs del último scraping
tail -20 ./data/scrape.log
```

## ✅ Checklist de primera ejecución

- [ ] Node.js/npm/Docker instalados
- [ ] Proyecto descargado
- [ ] `.env` copiado desde `.env.example`
- [ ] Verificación de setup correcta: `./verify-setup.sh`
- [ ] Primera búsqueda exitosa
- [ ] Resultados en `./data/results.json`
- [ ] JSON tiene estructura esperada (query, results, status)
- [ ] Logs en `./data/scrape.log`

¡Listo! 🎉
