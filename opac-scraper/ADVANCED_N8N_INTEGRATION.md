# INTEGRACIÓN AVANZADA CON N8N

## Arquitectura de integración

```
┌─────────────────┐
│   n8n Workflow  │
│   (HTTP Request)│
└────────┬────────┘
         │ POST /webhook/search
         ↓
┌─────────────────┐
│   Docker Host   │
│  (Create & run) │
└────────┬────────┘
         │ docker run opac-scraper
         ↓
┌─────────────────────────────┐
│  Container: opac-scraper    │
│  - Playwright browser       │
│  - Scraping logic           │
│  - JSON output              │
└────────┬────────────────────┘
         │ POST results webhook
         ↓
┌─────────────────┐
│   n8n Webhook   │
│   (HTTP POST)   │
└────────┬────────┘
         │
         ↓
    ┌─────────────────────────┐
    │  Procesamiento n8n:     │
    │  - DB insert            │
    │  - Slack notification   │
    │  - Email                │
    └─────────────────────────┘
```

## Opción 1: Docker Socket Proxy (Recomendado)

### Setup inicial

1. **Crear network Docker**:
```bash
docker network create opac-network
```

2. **Ejecutar socat proxy** (permite que n8n acceda a Docker):
```bash
docker run -d \
  --name docker-proxy \
  --network opac-network \
  -v /var/run/docker.sock:/var/run/docker.sock \
  alpine/socat \
  TCP-LISTEN:2375,fork UNIX-CONNECT:/var/run/docker.sock
```

3. **Iniciar n8n** con acceso al proxy:
```bash
docker run -d \
  --name n8n \
  --network opac-network \
  -p 5678:5678 \
  -e N8N_HOST=localhost \
  -e DOCKER_HOST=tcp://docker-proxy:2375 \
  n8nio/n8n:latest
```

### Workflow en n8n

**Nodo 1: Webhook HTTP Trigger**
```
Path: /opac-search
Method: POST
Body: { query: "calculo", maxPages: 3 }
```

**Nodo 2: Execute Docker Container**
```
Docker Host: tcp://docker-proxy:2375
Image: opac-univalle-scraper:latest
Env Vars:
  - SEARCH_QUERY: {{ $json.query }}
  - MAX_PAGES: {{ $json.maxPages || 3 }}
  - N8N_WEBHOOK_URL: http://n8n:5678/webhook/opac-results
```

**Nodo 3: Webhook para resultados**
```
Path: /opac-results
Method: POST
```

**Nodo 4: Procesar JSON**
```javascript
const data = $input.first().json;
return {
  ...data,
  processed_at: new Date().toISOString(),
  book_count: data.results.length
};
```

**Nodo 5: Guardar en DB / Notificar**
```
PostgreSQL Insert / Slack / Email / etc.
```

## Opción 2: Llamadas HTTP a Script Wrapper

### Script wrapper (Python)

```python
# wrapper_docker.py
from flask import Flask, request, jsonify
import subprocess
import json
import os
from pathlib import Path

app = Flask(__name__)
DATA_DIR = Path('./opac-data')

@app.route('/search', methods=['POST'])
def search():
    data = request.json
    query = data.get('query', 'calculo')
    
    # Ejecutar Docker
    env = os.environ.copy()
    env.update({
        'SEARCH_QUERY': query,
        'OUTPUT_PATH': f'/data/results_{query}.json'
    })
    
    result = subprocess.run([
        'docker', 'run', '--rm',
        '-e', f'SEARCH_QUERY={query}',
        '-v', f'{DATA_DIR}:/data',
        'opac-univalle-scraper:latest'
    ], capture_output=True, text=True)
    
    if result.returncode != 0:
        return jsonify({'error': result.stderr}), 500
    
    # Leer resultado
    result_file = DATA_DIR / f'results_{query}.json'
    if result_file.exists():
        with open(result_file) as f:
            return jsonify(json.load(f))
    
    return jsonify({'error': 'No output'}), 500

if __name__ == '__main__':
    DATA_DIR.mkdir(exist_ok=True)
    app.run(host='0.0.0.0', port=8000)
```

### Docker Compose para wrapper

```yaml
version: '3.8'

services:
  wrapper:
    image: python:3.11
    volumes:
      - ./wrapper_docker.py:/app/wrapper.py
      - /var/run/docker.sock:/var/run/docker.sock
      - ./opac-data:/data
    ports:
      - "8000:8000"
    command: bash -c "pip install flask && python /app/wrapper.py"
    networks:
      - opac-network

  n8n:
    image: n8nio/n8n:latest
    ports:
      - "5678:5678"
    depends_on:
      - wrapper
    networks:
      - opac-network

networks:
  opac-network:
```

### n8n: Usar HTTP Request

```
HTTP Request node:
- Method: POST
- URL: http://wrapper:8000/search
- Body: { query: "{{ $json.search_term }}" }
```

## Opción 3: Ejecutar directamente Node.js

### Módulo Node.js para importar

```javascript
// index.js
const { OpacScraper, Config } = require('./scraper.js');

async function search(query, maxPages = 3) {
  const config = new Config();
  config.searchQuery = query;
  config.maxPages = maxPages;
  
  const logger = console;
  const scraper = new OpacScraper(config, logger);
  
  return await scraper.scrape();
}

module.exports = { search };
```

### n8n: Ejecutar código

```javascript
const { search } = require('/path/to/opac-scraper/index.js');

const results = await search(
  $json.query,
  $json.maxPages || 3
);

return results;
```

## Caso de uso: Búsqueda batch desde n8n

### Workflow de batch

```
Webhook trigger → For each query → Execute scraper → Aggregate results → Save to DB
```

### Payload de entrada

```json
{
  "queries": ["cálculo", "física", "química"],
  "maxPages": 2
}
```

### Salida consolidada

```json
{
  "timestamp": "2025-12-24T...",
  "searches": [
    {
      "query": "cálculo",
      "total_results": 25,
      "pages_scraped": 2
    },
    {
      "query": "física",
      "total_results": 18,
      "pages_scraped": 2
    },
    {
      "query": "química",
      "total_results": 30,
      "pages_scraped": 2
    }
  ]
}
```

## Alertas y monitoreo

### Detectar errores

```javascript
// En nodo de función de n8n
if ($input.first().json.status === 'error') {
  // Enviar alerta
  // POST a Slack, PagerDuty, etc.
}
```

### Métricas útiles

```javascript
const results = $input.first().json;

return {
  status: results.status,
  total_results: results.total_results,
  pages_scraped: results.pages_scraped,
  results_per_page: results.total_results / results.pages_scraped,
  timestamp: results.timestamp,
  query: results.query
};
```

## Seguridad y autenticación

### Proteger webhook en n8n

1. **Usar tokens**:
```yaml
N8N_WEBHOOK_SECRETTOKEN: your-secret-token
```

2. **En workflow**:
```
GET /webhook/opac-search?token=your-secret-token
```

3. **Validar en Docker**:
```bash
curl -H "Authorization: Bearer $TOKEN" \
  http://n8n:5678/webhook/opac-search
```

### Rate limiting

```javascript
// En wrapper o nodo n8n
const lastSearchTime = {};

function canSearch(query) {
  const now = Date.now();
  const last = lastSearchTime[query] || 0;
  
  if (now - last < 60000) { // 1 minuto
    throw new Error('Rate limited');
  }
  
  lastSearchTime[query] = now;
  return true;
}
```

## Troubleshooting

### Docker socket access denied

```bash
# Solución: Ejecutar socat proxy
docker run -d \
  --name docker-proxy \
  -v /var/run/docker.sock:/var/run/docker.sock \
  alpine/socat \
  TCP-LISTEN:2375,fork UNIX-CONNECT:/var/run/docker.sock
```

### n8n no puede alcanzar servicio

- Usar `host.docker.internal` en lugar de `localhost`
- Asegurar que están en la misma network Docker
- Verificar firewall/puertos

### Webhook timeout

- Aumentar timeout en n8n (default 30s)
- Aumentar `WAIT_SELECTOR_TIMEOUT` en scraper
- Considerar usar webhooks async

## Ejemplos completos

### Integración básica

Ver: `n8n-workflow-example.json`

### Script wrapper

Ver: `wrapper_docker.py` (arriba)

### Batch processing

Ver: `batch_scraper.py` en repo

## Performance y escalado

### Para múltiples búsquedas simultáneas

1. **Usar pool de containers**:
```bash
for i in {1..3}; do
  docker run -d \
    -e SEARCH_QUERY="query$i" \
    -v ./data:/data \
    opac-univalle-scraper
done
```

2. **Usar docker-compose con replicas** (v3.8+):
```yaml
services:
  scraper:
    deploy:
      replicas: 3
```

3. **Kubernetes deployment**:
```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: opac-scraper
spec:
  replicas: 3
  template:
    spec:
      containers:
      - name: scraper
        image: opac-univalle-scraper:latest
        env:
        - name: SEARCH_QUERY
          valueFrom:
            fieldRef:
              fieldPath: metadata.name
```

## Logs y debugging

### Ver logs de container

```bash
docker logs opac-$(date -d '5 minutes ago' +%s)
```

### Acceso a logs desde n8n

```javascript
const fs = require('fs');
const logs = fs.readFileSync('/data/scrape.log', 'utf-8');
return { logs: JSON.parse(logs) };
```

### Persistencia de logs

```yaml
volumes:
  - name: opac-logs
    persistentVolumeClaim:
      claimName: opac-logs-pvc
```

## Referencias

- [n8n Docker Nodes](https://docs.n8n.io/integrations/builtin/nodes/n8n-nodes-base.docker/)
- [Docker API](https://docs.docker.com/engine/api/)
- [n8n Webhooks](https://docs.n8n.io/workflows/create/webhook/)
