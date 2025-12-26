# OPAC Univalle Scraper

Servicio automatizado en Node.js + Playwright para buscar libros en el OPAC (Online Public Access Catalog) de la Universidad del Valle, empaquetado en Docker.

## 📋 Descripción

Este proyecto automatiza búsquedas en el OPAC de la Universidad del Valle (https://opac.univalle.edu.co/cgi-olib/) usando Playwright para ejecutar JavaScript y Chromium headless. Los resultados se retornan en JSON estructurado y pueden integrarse con n8n.

### ¿Por qué Playwright?

El OPAC de Univalle (OLIB Folio) no expone una API REST. La interfaz es dinámica:
- Las funciones internas se inyectan vía JavaScript (`/cgi-olib/?action=javascript`)
- La sesión se mantiene a través de `SessionID` en variables globales
- Los resultados se generan en el DOM mediante `<td class="hitlist_ticol">`

Por tanto, **es necesario ejecutar un navegador real** para que la sesión y funciones estén disponibles.

## 🚀 Quick Start

### Opción 1: Docker (Recomendado)

```bash
# Construir imagen
docker build -t opac-univalle-scraper .

# Ejecutar búsqueda simple
docker run --rm \
  -e SEARCH_QUERY="calculo" \
  -v $(pwd)/data:/data \
  opac-univalle-scraper

# Con webhook de n8n
docker run --rm \
  -e SEARCH_QUERY="calculo" \
  -e N8N_WEBHOOK_URL="http://host.docker.internal:5678/webhook/opac-search" \
  -v $(pwd)/data:/data \
  opac-univalle-scraper
```

### Opción 2: Local (Node.js)

```bash
# Instalar dependencias
npm install

# Configurar variables de entorno
cp .env.example .env
# Editar .env con tus valores

# Ejecutar
npm start

# O modo desarrollo (interfaz visible)
npm run dev
```

## 📦 Instalación

### Requisitos previos

- **Docker**: v20.10+ (recomendado)
- **Node.js**: v18+ (si ejecutar localmente)
- **Navegador**: Playwright instala Chromium automáticamente

### Instalación local

```bash
git clone <repo-url>
cd opac-scraper
npm install
npx playwright install chromium
```

### Instalación Docker

```bash
docker build -t opac-univalle-scraper .
```

## ⚙️ Configuración

### Variables de entorno

| Variable | Requerido | Default | Descripción |
|----------|-----------|---------|-------------|
| `SEARCH_QUERY` | ✅ | - | Término de búsqueda (ej: "calculo", "física") |
| `OUTPUT_PATH` | ❌ | `/data/results.json` | Ruta para guardar resultados JSON |
| `N8N_WEBHOOK_URL` | ❌ | - | URL webhook de n8n para POST de resultados |
| `MAX_PAGES` | ❌ | `3` | Máximo de páginas a recorrer |
| `HEADLESS` | ❌ | `true` | Ejecutar en modo headless (true/false) |
| `TIMEZONE` | ❌ | `America/Bogota` | Zona horaria del navegador |
| `RATE_LIMIT_MS` | ❌ | `1500` | ms entre acciones (respetar servidor) |
| `NAVIGATION_TIMEOUT` | ❌ | `30000` | Timeout navegación (ms) |
| `WAIT_SELECTOR_TIMEOUT` | ❌ | `20000` | Timeout espera de elementos (ms) |
| `USER_AGENT` | ❌ | Chrome moderno | User-Agent personalizado |

### Archivo .env

```bash
cp .env.example .env
# Editar según necesidades
```

## 📤 Output

### Estructura JSON

```json
{
  "query": "calculo",
  "timestamp": "2025-12-24T15:30:45.123-05:00",
  "pages_scraped": 1,
  "total_results": 2,
  "status": "success",
  "results": [
    {
      "title": "Cálculo Vectorial",
      "authors": "Jerrold E. Marsden; Anthony Tromba",
      "year": "2004",
      "isbn": "9788478290161",
      "type": "Libros/Impreso - Libros",
      "copies": 3,
      "raw_html": "<td class=\"hitlist_ticol\">...</td>"
    }
  ]
}
```

### Estados posibles

- **`success`**: Búsqueda completada, resultados encontrados
- **`no_results`**: Búsqueda completada sin resultados
- **`error`**: Falló el scraping (timeout, bloqueo, etc.)
- **`blocked`**: Detectado captcha o bloqueo de servidor

### Salidas

1. **Archivo JSON**: `results.json` (en ruta `OUTPUT_PATH`)
2. **Log detallado**: `scrape.log` (en ruta de datos)
3. **Webhook POST**: Si `N8N_WEBHOOK_URL` está configurado
4. **stdout**: Último resultado impreso a consola

## 🔗 Integración con n8n

### Workflow básico

1. **Trigger HTTP**: POST a webhook personalizado con `SEARCH_QUERY`
2. **Ejecutar container Docker**: Pasar variables de entorno
3. **Leer resultados**: Desde volumen o webhook callback

### Ejemplo: Ejecutar desde n8n

```json
{
  "nodes": [
    {
      "name": "HTTP Request",
      "type": "n8n-nodes-base.httpRequest",
      "typeVersion": 1,
      "position": [250, 300],
      "parameters": {
        "method": "POST",
        "url": "http://docker.host:9000/containers/create?name=opac-{{ Date.now() }}",
        "body": {
          "Image": "opac-univalle-scraper:latest",
          "Env": [
            "SEARCH_QUERY={{ $json.query }}",
            "N8N_WEBHOOK_URL={{ $env.N8N_WEBHOOK_URL }}"
          ]
        }
      }
    }
  ]
}
```

### Webhook de retorno

Configura en n8n:
```
N8N_WEBHOOK_URL=http://localhost:5678/webhook/opac-search
```

El scraper POSTea resultados automáticamente si está configurado.

## 🖥️ Uso

### Docker Compose

```bash
# Archivo .env preconfigurado
docker-compose up opac-scraper

# Con variables personalizadas
SEARCH_QUERY="novela" docker-compose up opac-scraper

# Con logs
docker-compose up --logs-driver=splunk opac-scraper
```

### Docker CLI directo

```bash
# Búsqueda simple
docker run --rm \
  -e SEARCH_QUERY="história" \
  -v ./data:/data \
  opac-univalle-scraper

# Con argumentos avanzados
docker run --rm \
  -e SEARCH_QUERY="programación" \
  -e MAX_PAGES=5 \
  -e HEADLESS=false \
  -e RATE_LIMIT_MS=2000 \
  -v ./data:/data \
  opac-univalle-scraper

# Modo debug (interfaz visible)
docker run --rm \
  -e SEARCH_QUERY="test" \
  -e HEADLESS=false \
  -v ./data:/data \
  opac-univalle-scraper
```

### Node.js local

```bash
# Setup
npm install
npx playwright install

# Ejecutar
SEARCH_QUERY="calculo" npm start

# Modo debug
SEARCH_QUERY="calculo" HEADLESS=false npm run dev

# Múltiples búsquedas
for query in "calculo" "física" "química"; do
  SEARCH_QUERY="$query" npm start
done
```

## 📊 Selectors y Parsing

### Estructura HTML del OPAC

El HTML resultante tiene esta estructura:

```html
<td class="hitlist_ticol">
  <!-- Título del libro -->
  <a href="/cgi-olib/...">Título del Libro</a>
  
  <!-- Metadata (autores, ISBN, etc.) -->
  <div class="extras">
    <i>Autor1; Autor2</i>
    <br/>
    ISBN: 9788478290161
    <br/>
    Ejemplares: 3
  </div>
  
  <!-- Tipo -->
  <span class="tihitlist_l3">Libros/Impreso - Libros</span>
</td>
```

### Selectors principales

| Campo | Selector | Fallback |
|-------|----------|----------|
| **Título** | `td.hitlist_ticol a` | innerText |
| **Autores** | `.extras i` | Extraer de `.extras` |
| **Año** | Regex: `/\b(19\|20)\d{2}\b/` | Desde título o extras |
| **ISBN** | Regex: `/ISBN:\s*([\d\-Xx]+)/i` | Desde `.extras` |
| **Ejemplares** | Regex: `/Ejemplares:\s*(\d+)/i` | Del `.extras` |
| **Tipo** | `.tihitlist_l3` | Desde span de tipo |

### Ejemplo de parsing

```javascript
// Extraer del HTML
const title = td.querySelector('a').innerText.trim();
const extraText = td.querySelector('.extras').innerText;

// Regex para ISBN
const isbn = extraText.match(/ISBN:\s*([\d\-Xx]+)/i)?.[1];

// Regex para ejemplares
const copies = extraText.match(/Ejemplares:\s*(\d+)/i)?.[1];

// Extraer año
const year = title.match(/\b(19|20)\d{2}\b/)?.[0];
```

## 📝 Logging

Logs guardados en `scrape.log` con estructura:

```json
[
  {
    "timestamp": "2025-12-24T15:30:45.123Z",
    "level": "INFO",
    "message": "Starting scrape operation",
    "query": "calculo",
    "maxPages": 3
  },
  {
    "timestamp": "2025-12-24T15:30:50.456Z",
    "level": "INFO",
    "message": "Results extracted",
    "count": 15
  }
]
```

### Niveles de log

- **`DEBUG`**: Información detallada (selectors encontrados, tiempos)
- **`INFO`**: Eventos normales (inicio, navegación, extracción)
- **`ERROR`**: Fallos (timeouts, errores de parsing, conexión)

## 🛡️ Robustez y Edge Cases

### Manejo de errores

| Caso | Acción |
|------|--------|
| No encuentra búsqueda input | Intenta múltiples selectors, luego llama `gnoSearch()` |
| Timeout esperando resultados | Continúa sin páginación, retorna lo encontrado |
| Resultados vacíos | Retorna `status: "no_results"` |
| Captcha/Bloqueo | Detecta y retorna `status: "blocked"` |
| Fallo JavaScript | Espera con timeout, falsa gracefully |

### Rate limiting y ética

- Espera configurable entre acciones (default: 1.5s)
- Respeta `robots.txt` conceptualmente (sin evasión)
- User-Agent realista para evitar bloqueos
- No intenta burlar CAPTCHA
- Máximo de páginas configurable

## 🧪 Testing

### Caso 1: Búsqueda básica

```bash
docker run --rm \
  -e SEARCH_QUERY="calculo" \
  -v ./data:/data \
  opac-univalle-scraper
```

**Esperado**: Mínimo 1 resultado con estructura válida.

### Caso 2: Sin resultados

```bash
docker run --rm \
  -e SEARCH_QUERY="zzzzxyzabc999" \
  -v ./data:/data \
  opac-univalle-scraper
```

**Esperado**: `status: "no_results"`, `results: []`.

### Caso 3: Paginación

```bash
docker run --rm \
  -e SEARCH_QUERY="el" \
  -e MAX_PAGES=3 \
  -v ./data:/data \
  opac-univalle-scraper
```

**Esperado**: `pages_scraped: 2-3`, múltiples resultados.

### Caso 4: Timeout

```bash
docker run --rm \
  -e SEARCH_QUERY="test" \
  -e NAVIGATION_TIMEOUT=1000 \
  -v ./data:/data \
  opac-univalle-scraper
```

**Esperado**: `status: "error"`, exit code 1.

## 📚 Ejemplos completos

### Búsqueda única

```bash
docker run --rm \
  -e SEARCH_QUERY="ingeniería" \
  -v ./data:/data \
  opac-univalle-scraper

cat ./data/results.json
```

### Búsqueda batch (múltiples términos)

```bash
#!/bin/bash
queries=("cálculo" "física" "química" "programación")

for q in "${queries[@]}"; do
  echo "Buscando: $q"
  docker run --rm \
    -e SEARCH_QUERY="$q" \
    -v ./data:/data \
    opac-univalle-scraper
  
  # Guardar resultado con timestamp
  mv ./data/results.json ./data/results_${q}_$(date +%s).json
done
```

### Con n8n (webhook)

```bash
# Asumiendo n8n en localhost:5678
docker run --rm \
  -e SEARCH_QUERY="libro" \
  -e N8N_WEBHOOK_URL="http://host.docker.internal:5678/webhook/opac-search" \
  -v ./data:/data \
  opac-univalle-scraper
```

### Modo debug (interfaz visible)

```bash
docker run --rm \
  -e SEARCH_QUERY="test" \
  -e HEADLESS=false \
  -v ./data:/data \
  opac-univalle-scraper

# Se abrirá navegador Chrome
```

## 🔍 Troubleshooting

### Problema: "Timeout esperando selectores"

**Síntomas**: `ERROR Failed to load base URL`

**Soluciones**:
1. Aumentar `WAIT_SELECTOR_TIMEOUT`: `-e WAIT_SELECTOR_TIMEOUT=40000`
2. Aumentar `NAVIGATION_TIMEOUT`: `-e NAVIGATION_TIMEOUT=45000`
3. Ejecutar con `HEADLESS=false` para ver qué sucede
4. Verificar conectividad a `opac.univalle.edu.co`

```bash
docker run --rm \
  -e SEARCH_QUERY="test" \
  -e WAIT_SELECTOR_TIMEOUT=40000 \
  -e HEADLESS=false \
  -v ./data:/data \
  opac-univalle-scraper
```

### Problema: "No se encuentra el search input"

**Síntomas**: Búsqueda no se ejecuta, resultado vacío

**Soluciones**:
1. OPAC cambió selectors HTML → revisar inspector en `HEADLESS=false`
2. JavaScript no ejecutado → verificar logs
3. Rate limit muy bajo → aumentar `RATE_LIMIT_MS`

### Problema: "POST a webhook falla"

**Síntomas**: `ERROR Failed to POST to webhook`

**Soluciones**:
1. Verificar URL: `curl -X POST http://webhook-url/path`
2. Desde Docker: usar `host.docker.internal` en lugar de `localhost`
3. Firewall: abrir puerto en máquina host
4. n8n debe estar escuchando en la URL especificada

```bash
# Verificar n8n
docker exec n8n curl http://localhost:5678/health
```

### Problema: "Chromium se cuelga"

**Síntomas**: Container no termina, CPU alta

**Soluciones**:
1. Aumentar recursos: `--memory 2G`
2. Reducir `MAX_PAGES`
3. Revisión de logs: `docker logs opac-scraper`
4. Forzar timeout: `timeout 120 docker run ...`

## 📖 API interna (Node.js)

Si usas el proyecto como módulo:

```javascript
const { OpacScraper, Config, Logger } = require('./scraper.js');

const config = new Config();
config.searchQuery = 'calculo';
config.maxPages = 2;

const logger = new Logger();
const scraper = new OpacScraper(config, logger);

const output = await scraper.scrape();
console.log(output);
```

## 🐳 Docker registry

Para publicar tu imagen:

```bash
docker tag opac-univalle-scraper:latest myregistry/opac-univalle-scraper:1.0.0
docker push myregistry/opac-univalle-scraper:1.0.0
```

Luego usar en docker-compose.yml:
```yaml
image: myregistry/opac-univalle-scraper:1.0.0
```

## 📄 Licencia

MIT

## 👤 Autor

Basado en investigación técnica del OPAC Univalle (OLIB Folio).

## 🤝 Contribuciones

Las contribuciones son bienvenidas. Por favor:
1. Fork el repo
2. Crea una rama: `git checkout -b feature/mejora`
3. Commit: `git commit -am 'Agrega mejora'`
4. Push: `git push origin feature/mejora`
5. Abre un Pull Request

## 📞 Soporte

Para reportar problemas:
1. Revisa logs: `cat data/scrape.log`
2. Intenta con `HEADLESS=false` para debugging visual
3. Abre un issue con:
   - Output de logs
   - Comando ejecutado
   - Salida de `docker --version` y `node --version`

## 📑 Referencias

- [Playwright Documentation](https://playwright.dev/)
- [OLIB Folio OPAC](https://opac.univalle.edu.co/cgi-olib/)
- [n8n Webhooks](https://docs.n8n.io/workflows/create/webhook/)
- [Docker Best Practices](https://docs.docker.com/develop/dev-best-practices/)
