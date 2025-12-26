Prompts:

1. Desarrolla un servicio en Node.js + Playwright (Headless Chromium) empaquetado en Docker que automatice la búsqueda de libros en el OPAC de la Universidad del Valle (https://opac.univalle.edu.co/cgi-olib/) y devuelva un JSON estructurado con la información encontrada. El servicio debe poder recibir una consulta (palabra o título) por variable de entorno / argumento y devolver (o postear) los resultados para que n8n los pueda consumir.

Contexto técnico (lo que ya investigamos)

Este OPAC no funciona como API stateless: la página se arma dinámicamente por JavaScript (incluye jquery.cookie.js, gnosys_*.js, etc.).

El HTML inicial contiene líneas como: var SessionID = 14748021; y scripts que inyectan /cgi-olib/?action=javascript. Por tanto es necesario ejecutar JS en un navegador para que la sesión y funciones internas queden definidas.

Los resultados de búsqueda finales contienen celdas <td class="hitlist_ticol"> con la información del libro (título en el a, autores en span.extras > i, ISBN: ####, Ejemplares:). Ese es el selector principal para extraer datos.

Requisitos funcionales (qué debe hacer exactamente)

Cargar la URL base: https://opac.univalle.edu.co/cgi-olib/ y esperar a que se ejecute el JavaScript necesario.

Esperar a que el JavaScript inyectado (?action=javascript) haya terminado y que la UI esté lista.

Realizar una búsqueda con la cadena dada (por ejemplo "calculo"): ingresar texto en el input de búsqueda o invocar la función gnoSearch() si está disponible, y/o hacer clic en el botón de búsqueda.

Esperar los resultados: detectar la aparición de al menos un td.hitlist_ticol.

Extraer, por cada resultado, estos campos mínimos:

title (texto del a dentro de td.hitlist_ticol),

authors (texto del span.extras i),

year (si aparece en el título o metadata; extraer con regex),

isbn (buscar ISBN: seguido de dígitos y guiones),

type (texto en span.tihitlist_l3 o icon alt),

copies / ejemplares (buscar Ejemplares:),

raw_html (opcional: HTML del td para debug).

Soporte de paginación: si hay varias páginas, iterar y recopilar hasta un límite configurable (p. ej. 3 páginas por consulta, configurable).

Output: devolver un JSON con esquema (ver más abajo). El servicio puede:

Guardar results.json en /data (volumen), y/o

POSTear el JSON a un webhook que se pase por env var N8N_WEBHOOK_URL (opcional), y/o

Imprimir el JSON por stdout (modo CLI).

Requisitos no funcionales / operativos

Empaquetar todo en Docker: Dockerfile y (opcional) docker-compose.yml. La imagen debe incluir Node.js y Playwright (con los navegadores necesarios).

Usar PLAYWRIGHT_BROWSERS_PATH=/ms-playwright o instalar navegadores durante la build para evitar descargas a runtime.

Parámetros configurables por ENV:

SEARCH_QUERY (string) — término a buscar.

OUTPUT_PATH (ruta donde escribir JSON).

N8N_WEBHOOK_URL (si se desea enviar los resultados a n8n).

MAX_PAGES (int) — paginación máxima a recorrer.

HEADLESS (true/false).

TZ o TIMEZONE = America/Bogota.

User-Agent personalizado configurable (evitar bloqueos).

Respetar buenas prácticas: rate limit por búsqueda (p. ej. 1–2s entre acciones), retries con backoff, y evitar stress al servidor.

Logging claro: DEBUG / INFO / ERROR. Guardar un log mínimo scrape.log.

Selector hints / cómo parsear el HTML (ejemplos exactos)

Selector de resultados: td.hitlist_ticol

Dentro de cada td.hitlist_ticol:

Título: td.hitlist_ticol a → .innerText.trim()

Extras (autores, ISBN, tipo): td.hitlist_ticol .extras → innerText o usar i para autores td.hitlist_ticol .extras i

ISBN regex: /ISBN:\s*([\d\-Xx]+)/i

Ejemplares regex: /Ejemplares:\s*(\d+)/i

Tipo: td.hitlist_ticol .tihitlist_l3 si existe.

Nota: si la estructura varía, usar innerText y regex tolerantes (split por <br> si es necesario).

Formato de salida (JSON) — obligatorio

{
  "query": "calculo",
  "timestamp": "2025-12-24T12:00:00-05:00",
  "pages_scraped": 1,
  "results": [
    {
      "title": "Guía práctica de Elementos Finitos en Estática (2017)",
      "authors": "Abasolo Bilbao, Mikel; Aguirrebeitia, Josu; Coria, Ibai; Heras, Iker",
      "year": "2017",
      "isbn": "9788428340335",
      "type": "Libros/Impreso - Libros",
      "copies": 1,
      "raw_html": "<td ...>...</td>"
    }
  ]
}


Integración con n8n

El agente debe poder POSTear resultados a N8N_WEBHOOK_URL si está definido.

Alternativamente, escribir a OUTPUT_PATH y n8n puede leer fichero o recoger artefacto con HTTP Request.

Docker / ejecución

Debe incluir un Dockerfile que:

Instale Node 18+ (o LTS),

npm install playwright y npx playwright install --with-deps (o instalar navegadores en build),

Copie el script y exponga CMD ["node", "scrape.js"].

Proporcionar docker-compose.yml ejemplo que monte /data y pase ENV variables.

Instrucciones de run:

docker build -t opac-scraper .

docker run --rm -e SEARCH_QUERY="calculo" -e N8N_WEBHOOK_URL="..." -v ./data:/data opac-scraper

Casos de prueba / acceptance criteria

Con SEARCH_QUERY=calculo el script debe retornar JSON con al menos 1 resultado (si el término existe).

Si el término no arroja resultados, devolver results: [] y status: "no_results".

Si el scraper falla por timeout o bloqueo, devolver status: "error" con error_message y exit code ≠ 0.

El servicio debe respetar MAX_PAGES y no excederlo.

Logs deben indicar: inicio, navigation timing, number of results, pages scraped, errors.

Edge cases y robustez

Manejar captchas / bloqueos: si detecta un captcha o bloqueos (página de bloqueo), el script debe abortar y reportar status: "blocked".

Manejar cambios en DOM: si no encuentra td.hitlist_ticol, buscar variantes como .hitlist o table.results.

Manejar páginas con JS dinámico: esperar selectores con timeout configurable (p. ej. 20–30s).

Seguridad y ética

Solo scrapear datos públicos (sin login).

Añadir header Respect-Robots: true en logs (no intenta evadir robots.txt).

Rate-limit y backoff.

Extras útiles (opcional, valorar implementar)

Modo headful para debugging (HEADLESS=false) y tomar screenshot del estado final.

Modo batch: aceptar un JSON con múltiples queries y procesarlas en serie.

Exponer una pequeña API (express) que reciba POST /search y devuelva resultados.

Notas finales / contexto adicional (pega esto en el repo README)

Indicar que este OPAC (OLIB Folio) necesita ejecución de JS y que por eso usamos Playwright.

Incluir ejemplos de selectors y comando docker.

Timezone: America/Bogota.

2. Implementa en n8n un flujo (workflow) llamado "Study Plan Builder" que automatice este proceso:

Recibir la petición del usuario (qué quiere estudiar).

Llamar a una IA (modelo a configurar por claves de API gestionadas por el cliente) para generar una lista inicial de libros recomendados (JSON).

Para cada libro de esa lista, llamar al scraper que ya está hecho (ver opciones abajo) y obtener los resultados reales de la biblioteca (JSON).

Agregar/normalizar los resultados (fusionar metadatos devueltos por el scraper).

Pasar la lista agregada a una segunda IA que:

Verifique la compatibilidad entre lo pedido por el usuario y los resultados encontrados;

Filtre / marque los libros útiles;

Genere un plan de estudios (por ejemplo, semanas, horas estimadas, orden de lectura y justificación).

Devolver el plan final (JSON) al solicitante (respuesta del webhook / guardar en archivo / enviar a webhook n8n del cliente).

Premisas técnicas (lo que ya existe / supuestos)

El cliente proporcionará las API KEYS para el/los modelos IA y las configurará en n8n (no las incluyas).

El scraper que ya implementó el otro agente puede ofrecerse de dos modos:

HTTP API (preferido): un pequeño servidor en el contenedor que expone POST /search y devuelve JSON con los resultados.

CLI / Docker: un script scrape.js ejecutable en el contenedor que toma SEARCH_QUERY y escribe results.json en /data.

Diseña la integración para soportar ambos casos; prioriza la API HTTP si está disponible.

Requisitos funcionales (workflow n8n paso a paso — nodos en inglés)

A — Entrada: webhook (Webhook)

Node name: Webhook - receive_request

HTTP Method: POST

Path: /study-request

Expected payload (JSON):

{
  "user_id": "uuid-or-email",
  "query": "Quiero estudiar cálculo multivariable para ingeniería",
  "preferences": {
    "language": "es",
    "max_books": 10,
    "max_pages": 3
  },
  "reply_webhook": "https://example.com/receive-plan" // optional
}


Behavior: responde inmediatamente con {"status":"processing","job_id":"<id>"} (200) para UX, y continúa el flujo (background).

B — Generar lista inicial con IA (OpenAI node o HTTP Request to model)

Node name: AI - generate_book_list

Input: {{$json["query"]}} y preferences

Prompt template (example):

User wants to study: {{query}}
Preferences: {{preferences}}
Generate up to {{preferences.max_books}} book recommendations (title + author + short reason why it's relevant + optional edition/year). Output MUST be a strict JSON array of objects:
[
  {"title":"...","author":"...","reason":"...","approx_year":"..."},
  ...
]


Output format expected:

[
  {"title":"Cálculo de varias variables", "author":"James Stewart", "reason":"Fundamentos para la multivariable", "approx_year":"2015"},
  ...
]


C — Preparar y normalizar la lista (Set / Function)

Node name: Set - normalize_recommendations

Asegurar que la salida sea un array en items y dividir en elementos para iterar.

D — Iterar lista → llamar scraper por libro (SplitInBatches / HTTP Request o Execute Command)

Node name: SplitInBatches - per_book (batch size: 1)

Dentro del loop:

If scraper API is available (preferred):

Node: HTTP Request - call_scraper_api

Method: POST

URL: {{ $env.SCRAPER_URL || 'http://scraper:3000/search' }}

Body (JSON):

{
  "query": "{{ $json.title }}",
  "max_pages": {{ $jsonPreferences.max_pages || 3 }},
  "debug": false
}


Response expected: JSON with schema {"query":"...","pages_scraped":1,"results":[{...}]}

Else (CLI / Docker):

Node: Execute Command (or Execute Command via n8n)

Ejecuta docker run --rm -e SEARCH_QUERY="{{ $json.title }}" -v /tmp/opac-data:/data opac-scraper o docker exec si container ya corre.

Luego leer archivo /data/results.json (use Read Binary File or HTTP Request to local endpoint).

Normalización del resultado del scraper (Function/Code node): asegurar campos title, authors, isbn, year, copies, raw_html.

E — Agregar resultados por libro (Merge / Code)

Acumular todos los resultados en un array all_results (Function node) con su source_recommendation (el título original sugerido por IA).

F — Llamar segunda IA para validar y crear plan (AI node)

Node name: AI - create_study_plan

Input:

{
  "original_query": {{$json["query"]}},
  "recommended_books": {{$json["recommendations"]}},
  "library_results": {{$json["all_results"]}}
}


Prompt (example):

You are an educational planner. The user asked: {{original_query}}.
Given the recommended books and the real library results (with titles, authors, year, ISBN, copies), filter and select the ones that match the user's needs.
Return a structured STUDY PLAN with: weekly modules, which books/chapters to use each week, estimated hours per week, and a short justification for each chosen resource.
Output MUST be strict JSON with fields:
{
  "plan_title":"...",
  "duration_weeks": 8,
  "weekly": [
    {"week":1,"goals":"...","resources":[{"title":"...","isbn":"...","pages":"..."}], "hours": 4, "notes":"..."},
    ...
  ],
  "sources": [ ... ],
  "compatibility_score": 0.87
}


Model: configurable; the client will provide keys.

G — Validaciones y branching (If / Switch)

Si AI devuelve compatibility_score < 0.4, crear un fallback:

Notify - human_review (send to Slack/email) and mark status: "needs_review".

Si results.length === 0 → return status: "no_library_results" with suggestions (ask AI for alternatives).

H — Entregar resultado final

Node name: Webhook - deliver_result or HTTP Request to reply_webhook if provided.

Also guardar plan.json en storage: Write Binary/File (local volume or S3).

En la respuesta del workflow, retornar al request origin el job_id y result_url o el JSON con plan.

Requisitos operativos / env vars (configuración)

OPENAI_API_KEY (o nombre del proveedor); el cliente lo pone en n8n credentials.

SCRAPER_URL (ej: http://scraper:3000/search) — endpoint del scraper (preferido).

SCRAPER_CLI (boolean) — si true usar docker run fallback.

N8N_WEBHOOK_URL (opcional) — para callbacks.

MAX_PAGES_DEFAULT (3), BATCH_SIZE (1), TIMEOUT_SCRAPER (60s).

TZ=America/Bogota.

Detalles técnicos importantes y ejemplos (n8n specifics)

Usa Webhook (Trigger) to start. Name nodes in English as above.

Usa OpenAI node if n8n has built-in, else HTTP Request to the model endpoint. Prefer structured output (JSON).

Use Expression Mode (fx) to access previous nodes: {{$node["SplitInBatches - per_book"].json["title"]}} or $json.title.

Use SplitInBatches to iterate book-by-book and avoid rate limits.

Use Function / Code nodes to transform and accumulate arrays:

// example to accumulate
const acc = $workflowContext.get('all_results') || [];
acc.push(...items);
$workflowContext.set('all_results', acc);
return items;


Set sensible timeouts and retries in HTTP Request nodes (3 retries, exponential backoff).

Log progress: create a Set node to store job_id, start time, status (writing into DB/file).

Formato y contratos de datos (ejemplos)

IA -> List of books

[
  {"title":"Cálculo Vol.1","author":"Author A"},
  {"title":"Introducción al Análisis","author":"Author B"}
]


Scraper -> results (per book)

{
  "query":"Cálculo Vol.1",
  "pages_scraped": 1,
  "results":[
    {"title":"Cálculo Vol.1","authors":"Author A","isbn":"123","year":"2010","copies":2,"raw_html":"<td>...</td>"}
  ]
}


Plan final (AI): usar el esquema ya descrito en la sección AI - create_study_plan.

Criterios de aceptación / Acceptance tests

Envío de POST /study-request con query devuelve 200 + job_id.

Por cada book generado por la IA, el scraper es invocado y devuelve JSON.

El segundo AI produce un plan en JSON con weekly y sources.

Si reply_webhook fue enviado, el plan se POSTea ahí.

Logs muestran tiempos y cantidad de resultados.

Retries y backoff funcionan en caso de timeout del scraper.

Workflow documentado en README con nodos y variables.

Errores y fallbacks

Si scraper responde blocked → marcar status: "blocked" y alertar.

Si IA no devuelve JSON válido → fallback: reintentar 1 vez con prompt más estricto, luego needs_review.

Si conexión a scraper falla → retry 3 veces y luego needs_review.

Seguridad y límites éticos

El proceso solo consulta contenido público sin login.

Añadir rate-limiting configurable y respetar tiempos.

Documentar en README que el proceso no debe usarse para scrapeo masivo sin autorización.

Entrega y documentación

Entregar workflow export (JSON) de n8n listo para importar.

README con instrucciones: cómo configurar SCRAPER_URL, claves IA, variables de entorno y probar el flujo.

Ejemplo de curl para iniciar el proceso y ejemplo de payload de salida.