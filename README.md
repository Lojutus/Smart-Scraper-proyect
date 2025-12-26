# Proyecto: Evaluación de IA generativa — OPAC Univalle (README)

**Resumen breve**
Este es un proyecto de prueba para evaluar los alcances de la IA generativa. Se probó en el desarrollo de un *scraper* para la página de la biblioteca de la Universidad del Valle, con el objetivo de generar un sistema que permita a los estudiantes de esa universidad estudiar temas de interés.

---

## Realización

Primero se realizó una investigación sobre la mejor manera de llevar a cabo este proyecto. Se evaluaron las posibilidades, se diseñó un plan de acción, se ejecutó, se depuró y finalmente se montó en un servicio de automatización de procesos (n8n).

---

## Plan de acción

* **Investigación:** se hizo ingeniería inversa a la página OPAC de la Universidad del Valle para determinar una forma eficiente de extraer datos sin una API oficial (la universidad no dispone de una).
* **Decisión técnica:** se concluyó que la mejor opción era usar un simulador de navegador dentro de un entorno aislado en Docker, porque muchas peticiones dependen de JavaScript y el servidor rechaza peticiones directas que no renderizan ese JavaScript.
* **Automatización y scraping:** se pidió a un agente de IA que recopilara información relevante y, con esos datos, se solicitó a otro agente que generara un scraper. Yo depuré los errores y monté todo en una API local que sirve para realizar búsquedas de información de libros.
* **Integración:** una vez la API estuvo funcionando, se integró todo en un servicio de automatización (n8n) con el objetivo final: un bot que, a partir de los libros disponibles en la biblioteca, genere un plan de estudios.
* **Cierre:** al finalizar, se exportó el flujo y se cerró el proyecto.

---

## Uso

Para usar este servicio es muy fácil: solo necesitas tener Docker instalado y un navegador para acceder a n8n.

### Pasos para ejecutar

1. Dirígete a la carpeta `opac-scraper`.
2. Ejecuta el siguiente comando para levantar los contenedores:

```bash
docker-compose up -d opac-scraper n8n
```

3. Abre tu navegador y entra al puerto local `5678` para acceder a n8n.
4. Importa el flujo `Study Plan Builder - Fixed` en n8n.
5. Coloca las credenciales de OpenAI (o las credenciales que utilices para la IA).

¡Listo!

---

## Observaciones

* El agente generó mucha documentación (más de 5.000 líneas) que puede contener imprecisiones, pero que puede ser útil si deseas entender en profundidad el funcionamiento de la API.
* Para llamar a la API se debe seguir un procedimiento concreto .

---

## Llamadas a la API

Esta seccion fue generada por AI

## API — Especificación 

### Base URL (local de desarrollo)

```
http://localhost:3000
```

---

### `GET /health`

* **Descripción**: Endpoint simple de comprobación de salud del servicio.
* **Ejemplo**:

  ```
  GET http://localhost:3000/health
  ```
* **Respuesta (ejemplo)**:

  ```json
  {"status":"healthy","service":"OPAC Univalle Scraper API","version":"1.0.0","timestamp":"..."}
  ```


---

### `POST /search`

* **Descripción**: Busca libros en el OPAC mediante el scraper. Se envía el texto de búsqueda en el cuerpo JSON.

* **URL**:

  ```
  POST http://localhost:3000/search
  ```

* **Headers requeridos**:

  * `Content-Type: application/json`

* **Body (JSON) — Obligatorio**:

  ```json
  {
    "query": "Deep Learning"
  }
  ```

* **Body (JSON) — Opcionales**:

  ```json
  {
    "query": "Machine Learning",
    "max_pages": 5,
    "debug": false
  }
  ```

  * `query` (string) — **OBLIGATORIO**, 1–100 caracteres aproximadamente (texto a buscar).
  * `max_pages` (number) — opcional; rango observado: **1–20** (controla cuántas páginas escanear; por defecto 3).
  * `debug` (boolean) — opcional; `true`/`false` para más logging/diagnóstico.

* **Notas observadas durante pruebas**:

  * La implementación actual del scraper devuelve **los primeros 10 resultados** por búsqueda (observación repetida en pruebas).
  * El scraper incluye en cada resultado un campo `raw_html` con el HTML de la ficha encontrada.

* **Ejemplos de request** :

  PowerShell:

  ```powershell
  $payload = @{
      query = "Deep Learning"
      max_pages = 5
      debug = $false
  } | ConvertTo-Json

  Invoke-WebRequest -Uri "http://localhost:3000/search" `
    -Method POST `
    -ContentType "application/json" `
    -Body $payload
  ```

  curl:

  ```bash
  curl -X POST http://localhost:3000/search \
    -H "Content-Type: application/json" \
    -d '{
      "query": "Machine Learning",
      "max_pages": 5,
      "debug": false
    }'
  ```

---

### Respuesta exitosa (ejemplo)

Cuando hay resultados, la API devuelve un objeto JSON con metadatos de la búsqueda y un array `results`. Ejemplo (adaptado de lo que se mostró en las pruebas):

```json
{
  "query": "Deep Learning",
  "pages_scraped": 5,
  "total_results": 23,
  "status": "success",
  "results": [
    {
      "title": "Deep Learning",
      "authors": "Ian Goodfellow",
      "year": 2016,
      "isbn": "978XXXXXXXXX",
      "type": "Libros/Impreso - Libros",
      "copies": 1,
      "raw_html": "<td ...>...</td>"
    }
    // ...
  ],
  "duration_ms": 4532,
  "timestamp": "2024-01-15T10:30:00Z"
}
```

**Campos observados en cada item de `results`**:

* `title` — título del registro encontrado.
* `authors` (o `author` en otras variantes) — autores como cadena.
* `year` — año de publicación (si está presente).
* `isbn` — ISBN (si está presente).
* `type` — tipo de material (ej. `Libros/Impreso - Libros`).
* `copies` — número de ejemplares disponibles (si se informa).
* `raw_html` — HTML bruto de la ficha (útil para parsing adicional).
* El objeto de respuesta también incluye `pages_scraped`, `total_results`, `duration_ms`, `timestamp`, y `status`.

---

### Respuesta cuando no hay resultados

Ejemplo provisto:

```json
{
  "query": "xyz123abc",
  "pages_scraped": 3,
  "total_results": 0,
  "status": "no_results",
  "results": [],
  "duration_ms": 2156,
  "timestamp": "2024-01-15T10:30:05Z"
}
```

---

### Códigos de error (observados / documentados)

* `400` — JSON inválido o parámetros faltantes (bad request).
* `405` — Método no permitido (por ejemplo, si no se usa `POST`).
* `413` — Payload muy grande (> 1 MB) (request entity too large).
* `504` — Timeout (el scraper tardó demasiado, > ~2 minutos).
* `500` — Error interno del servidor.

---

### Recomendaciones prácticas (basadas en pruebas)

* Usar `max_pages` bajo en pruebas (ej. `1` o `3`) para respuestas más rápidas y menos carga.
* En n8n: llamar a `/search` una vez por título (1 request por título) y luego reducir los campos que se pasan a la IA (solo `title` + `authors`) para ahorrar tokens.
* Tener en cuenta que el `raw_html` puede contener la información detallada si necesitas extraer campos adicionales (ej. número de ejemplares, ubicación).

---

### Ejemplo mínimo de uso en un flujo

1. Generar una lista de títulos (IA).
2. Por cada título, `POST /search` con `{ "query": "<título>", "max_pages": 1 }`.
3. Reducir la respuesta a `title` + `authors` (del `results`).
4. Consolidar en un texto plano y enviar a la IA para elaborar el plan de estudio.


---

## Licencia / Notas legales

Este proyecto no fue hecho con ánimo de lucro.

---

