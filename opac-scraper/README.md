# OPAC Univalle Scraper

Automatizador de búsquedas en OPAC Universidad del Valle usando Playwright.

## Requisitos

- Node.js >= 18.0.0
- Docker (opcional)

## Instalación

```bash
npm install
```

## Uso

### Opción 1: Ejecución Directa (Node.js)

```bash
# Con búsqueda específica
SEARCH_QUERY="cálculo" npm start

# Modo desarrollo (sin headless)
SEARCH_QUERY="cálculo" npm run dev
```

### Opción 2: API Server

```bash
node scraper-api.js
```

Endpoint: `POST http://localhost:3000/search`

Body:
```json
{
  "query": "cálculo",
  "max_pages": 3,
  "debug": false
}
```

### Opción 3: Docker

```bash
docker-compose up
```

## Variables de Entorno

- `SEARCH_QUERY` - Término de búsqueda (requerido en scraper.js)
- `MAX_PAGES` - Número de páginas a scrapear (default: 3)
- `HEADLESS` - Ejecutar en modo headless (default: true)
- `TIMEZONE` - Zona horaria (default: America/Bogota)
- `PORT` - Puerto para API (default: 3000)

## Por defecto

Los resultados se guardan en `/data/results.json`
