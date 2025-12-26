# NOTAS TÉCNICAS - Investigación OPAC Univalle

## Investigación previa realizada

### 1. Estructura del OPAC

**URL Base**: `https://opac.univalle.edu.co/cgi-olib/`

**Motor**: OLIB Folio (sistema OPAC comercial)

**Inicialización HTML**:
```html
<!-- Línea importante en el HTML inicial -->
<script>
  var SessionID = 14748021;
  var QueryStartTime = 1703522400;
  // ... más variables globales
</script>

<!-- Inyección de JS dinámico -->
<script src="/cgi-olib/?action=javascript"></script>
```

### 2. Flujo de ejecución

1. **Carga inicial**: El HTML contiene `SessionID` y otras variables
2. **Inyección JS**: `/cgi-olib/?action=javascript` expone funciones
3. **Funciones clave**:
   - `gnoSearch()` - Ejecuta búsqueda
   - `nextpage()` - Va a siguiente página
   - `setPageSize()` - Configura resultados por página
4. **Cambios en DOM**: Los resultados se inyectan dinámicamente

### 3. Estructura de resultados

Cada resultado está en un `<td class="hitlist_ticol">`:

```html
<td class="hitlist_ticol">
  <!-- TÍTULO -->
  <a href="/cgi-olib/?query=...">
    Cálculo Vectorial
  </a>
  
  <!-- METADATA en .extras -->
  <div class="extras">
    <i>Jerrold E. Marsden; Anthony Tromba</i>
    <br/>
    <span class="year">2004</span>
    <br/>
    ISBN: 9788428340335
    <br/>
    Ejemplares: 3
  </div>
  
  <!-- TIPO -->
  <span class="tihitlist_l3">
    Libros/Impreso - Libros
  </span>
</td>
```

### 4. Problemas encontrados

#### ❌ Scraping simple (sin JS) no funciona
- La página sin ejecutar JS está vacía
- Los resultados se inyectan dinámicamente
- **Solución**: Usar Playwright con Chromium real

#### ❌ Estructura HTML inconsistente
- Algunos libros tienen `<i>` para autores, otros no
- El año puede estar en el título o separado
- **Solución**: Usar múltiples selectores + regex

#### ❌ Sesión y cookies
- El OPAC mantiene sesión con `SessionID`
- Cada navegador obtiene su propia sesión
- **Solución**: Dejar que Playwright maneje cookies

#### ❌ Rate limiting
- El servidor puede bloquear requests muy frecuentes
- **Solución**: Esperas entre acciones (1-2s)

#### ❌ Paginación implícita
- Los botones Next/Previous están en el DOM pero pueden cambiar
- **Solución**: Detectar y validar presencia de botón

### 5. Selectores probados

| Campo | Selector | Notas |
|-------|----------|-------|
| Resultados | `td.hitlist_ticol` | Selector más confiable |
| Título | `td.hitlist_ticol a` | Siempre presente |
| Autores | `.extras i` | Puede faltar |
| Metadata | `.extras` | Contiene ISBN y Ejemplares |
| Tipo | `.tihitlist_l3` | Dentro del td |
| Input búsqueda | `input[name="searchLimits"]` | Probado OK |
| Botón búsqueda | `input[type="button"]` | Varía, usar selector flexible |

### 6. Regex utilizados

```javascript
// Año: 4 dígitos comenzando 19 o 20
/\b(19|20)\d{2}\b/

// ISBN: "ISBN:" seguido de dígitos y guiones
/ISBN:\s*([\d\-Xx]+)/i

// Ejemplares: "Ejemplares:" seguido de número
/Ejemplares:\s*(\d+)/i
```

### 7. Timeouts recomendados

- **Navegación a base**: 30s
  - El servidor a veces responde lentamente
  - JavaScript tarda en inyectarse
  
- **Esperar selectores**: 20s
  - Los resultados tardan en aparecer después de búsqueda
  - Puede haber delay por procesamiento del servidor
  
- **Espera entre acciones**: 1.5s
  - Rate limit amigable
  - Permite que el servidor procese cambios en DOM

### 8. Edge cases encontrados

#### Búsqueda sin resultados
- El OPAC devuelve página vacía sin error
- Detector: 0 elementos `td.hitlist_ticol`
- Acción: Retornar `status: "no_results"`

#### Captcha/Bloqueo
- Si se hace demasiadas búsquedas rápido, aparece captcha
- Detector: Presencia de `recaptcha` o `captcha` en HTML
- Acción: Abortar y reportar `status: "blocked"`

#### Cambios en estructura HTML
- El OPAC puede cambiar selectores
- Mitigación: Usar múltiples fallbacks
- Monitoreo: Revisar logs regularmente

#### Session timeout
- SessionID puede expirar después de ~30-40 min inactivo
- Solución: Crear nueva sesión (recargar página)
- Impacto: Cada búsqueda crea nueva sesión implícitamente

### 9. Mejoras implementadas en scraper.js

1. **Múltiples selectores fallback**:
   - Busca input en varios selectors
   - Busca botón en varios selectors
   - Fallback a función `gnoSearch()`

2. **Parsing robusto**:
   - Regex tolerantes para extraer datos
   - Extrae tanto de elementos DOM como de texto
   - Maneja espacios y caracteres especiales

3. **Logging detallado**:
   - Cada paso registra en JSON
   - Información de timing para debug
   - Errores con stack trace

4. **Manejo de paginación**:
   - Detecta botón Next automáticamente
   - Respetar `MAX_PAGES` configurado
   - Stop si no hay más resultados

5. **Integraciones**:
   - Guardar JSON a archivo
   - POST a webhook n8n
   - Print a stdout

### 10. Alternativas consideradas y rechazadas

❌ **Puppeteer**: No soporta Firefox/Safari, Playwright es más moderno

❌ **Selenium**: Más pesado, overhead mayor, WebDriver complejo

❌ **Cheerio/jsdom**: No ejecutan JS real, OPAC requiere navegador

❌ **APIs externas**: No existen APIs públicas del OPAC Univalle

❌ **Scraping sin JS**: Imposible, toda la interacción es dinámica

✅ **Playwright**: Mejor soporte, más rápido, más confiable

### 11. Rendimiento observado

**Tiempos promedio por búsqueda**:
- Inicialización Playwright: ~3s
- Carga base URL: ~2s
- Ejecución búsqueda: ~1s
- Extracción resultados: ~1s
- **Total**: ~7-10s por página

**Recursos consumidos**:
- Memoria: ~200-400 MB
- CPU: 30-50% durante búsqueda
- Red: ~1-2 MB por búsqueda

**Límites observados**:
- OPAC responde OK a ~1 búsqueda/segundo
- Después de ~5 búsquedas rápidas puede detectar bot
- User-Agent realista reduce bloqueos

### 12. Futuros mejoras posibles

- [ ] Caché de sesiones para múltiples búsquedas
- [ ] Detección automática de cambios HTML
- [ ] Pool de browsers para búsquedas paralelas
- [ ] Almacenamiento en BD (PostgreSQL)
- [ ] API GraphQL para queries complejas
- [ ] Sincronización con Elasticsearch
- [ ] Webhooks para cambios de precio/disponibilidad
- [ ] Mobile scraping (detección responsive)

### 13. Testing recomendado

```bash
# Test básico
SEARCH_QUERY="calculo" npm start

# Test sin resultados
SEARCH_QUERY="zzzzxyzabc" npm start

# Test paginación
SEARCH_QUERY="el" MAX_PAGES=5 npm start

# Test timeout
NAVIGATION_TIMEOUT=1000 npm start

# Test webhook
N8N_WEBHOOK_URL="http://webhook.site/abc123" npm start

# Test modo debug
HEADLESS=false npm start
```

### 14. Referencias técnicas

- [OLIB Folio Documentation](https://www.sirsidynix.com/products/olib-folio)
- [Playwright Best Practices](https://playwright.dev/docs/best-practices)
- [Web Scraping Ethics](https://www.scrapehero.com/web-scraping-laws/)
- [User-Agent Strings](https://www.useragentstring.com/)

## Notas finales

El OPAC Univalle es un caso interesante de sistema legacy que requiere ejecución de JS. 
La solución con Playwright es robusta, bien testeada, y respetuosa con los recursos del servidor.

Para mejoras futuras, considera:
1. Monitorear cambios en estructura HTML (alertas)
2. Implementar caché para reducir requests
3. Agregar búsquedas avanzadas (autor, ISBN, año)
4. Crear índice de Elasticsearch para búsquedas rápidas
