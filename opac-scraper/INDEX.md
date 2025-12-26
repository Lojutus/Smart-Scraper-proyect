# 📑 ÍNDICE DE DOCUMENTACIÓN - OPAC Univalle Scraper

## 🎯 Por dónde empezar

1. **¿Primera vez?** → Leer [QUICK_START.md](QUICK_START.md) (5 minutos)
2. **¿Necesitas detalles?** → Leer [README.md](README.md) (completo)
3. **¿Integración con n8n?** → Leer [ADVANCED_N8N_INTEGRATION.md](ADVANCED_N8N_INTEGRATION.md)
4. **¿Detalles técnicos?** → Leer [TECHNICAL_NOTES.md](TECHNICAL_NOTES.md)

## 📚 Documentación detallada

### Para usuarios finales

| Archivo | Propósito | Tiempo de lectura |
|---------|-----------|------------------|
| [QUICK_START.md](QUICK_START.md) | Guía de inicio rápido | 5 min |
| [README.md](README.md) | Documentación completa | 20 min |
| [PROJECT_SUMMARY.md](PROJECT_SUMMARY.md) | Resumen del proyecto | 10 min |

### Para desarrolladores

| Archivo | Propósito | Tiempo de lectura |
|---------|-----------|------------------|
| [TECHNICAL_NOTES.md](TECHNICAL_NOTES.md) | Investigación y selectors | 15 min |
| [ADVANCED_N8N_INTEGRATION.md](ADVANCED_N8N_INTEGRATION.md) | Integración avanzada | 20 min |

### Código y configuración

| Archivo | Propósito |
|---------|-----------|
| [scraper.js](scraper.js) | Script principal (~500 líneas) |
| [package.json](package.json) | Dependencias Node.js |
| [Dockerfile](Dockerfile) | Imagen Docker |
| [docker-compose.yml](docker-compose.yml) | Orquestación Docker |
| [.env.example](.env.example) | Template de configuración |

### Scripts de utilidad

| Script | Propósito | Plataforma |
|--------|-----------|-----------|
| [build-and-run.sh](build-and-run.sh) | Construir y ejecutar | Bash/Linux |
| [build-and-run.ps1](build-and-run.ps1) | Construir y ejecutar | PowerShell/Windows |
| [run-scraper.sh](run-scraper.sh) | Ejecutar búsqueda | Bash/Linux |
| [verify-setup.sh](verify-setup.sh) | Verificar ambiente | Bash/Linux |
| [batch_scraper.py](batch_scraper.py) | Búsquedas batch | Python 3 |

### Ejemplos y templates

| Archivo | Propósito |
|---------|-----------|
| [example_result.json](example_result.json) | Salida JSON de ejemplo |
| [n8n-workflow-example.json](n8n-workflow-example.json) | Workflow n8n |

### Configuración del proyecto

| Archivo | Propósito |
|---------|-----------|
| [.gitignore](.gitignore) | Exclusiones git |
| [.dockerignore](.dockerignore) | Exclusiones Docker |

## 🗺️ Mapa de documentación

```
INICIO
   ↓
¿Primera vez?
   ├─ SÍ → QUICK_START.md → README.md
   └─ NO → ¿Necesitas...?
          ├─ Técnica → TECHNICAL_NOTES.md
          ├─ n8n → ADVANCED_N8N_INTEGRATION.md
          ├─ Resumen → PROJECT_SUMMARY.md
          └─ Código → scraper.js / Dockerfile
```

## 📖 Guía de lectura por caso de uso

### Caso 1: Ejecutar búsqueda simple

**Lectura recomendada:**
1. QUICK_START.md (5 min)
2. .env.example (2 min)
3. Ejecutar: `docker build && docker run ...`

**Archivos relevantes:**
- scraper.js (líneas 1-100: configuración)
- docker-compose.yml (ejemplo)

### Caso 2: Integrar con n8n

**Lectura recomendada:**
1. README.md "Integración con n8n" (5 min)
2. ADVANCED_N8N_INTEGRATION.md (20 min)
3. n8n-workflow-example.json (copiar y adaptar)

**Archivos relevantes:**
- scraper.js (líneas 300-350: webhook POST)
- ADVANCED_N8N_INTEGRATION.md (completo)

### Caso 3: Desarrollar mejoras

**Lectura recomendada:**
1. TECHNICAL_NOTES.md (investigación) (15 min)
2. scraper.js (estudiar código) (20 min)
3. README.md "Selectors y Parsing" (10 min)

**Archivos relevantes:**
- scraper.js (completo)
- TECHNICAL_NOTES.md (selectors y regex)

### Caso 4: Desplegar en producción

**Lectura recomendada:**
1. README.md (completo) (20 min)
2. TECHNICAL_NOTES.md "Testing" (10 min)
3. Dockerfile (revisar) (5 min)
4. docker-compose.yml (configurar) (10 min)

**Archivos relevantes:**
- Dockerfile
- docker-compose.yml
- README.md "Non-functional requirements"

### Caso 5: Debugging/Troubleshooting

**Lectura recomendada:**
1. README.md "Troubleshooting" (10 min)
2. TECHNICAL_NOTES.md "Edge cases" (10 min)
3. QUICK_START.md "Help" (5 min)

**Archivos relevantes:**
- README.md (sección Troubleshooting)
- TECHNICAL_NOTES.md
- scraper.js (líneas 200-250: logging)

## 🎯 Búsqueda rápida por tema

### Configuración
- [README.md](README.md#-configuración)
- [.env.example](.env.example)
- [scraper.js](scraper.js) líneas 10-50

### Docker
- [Dockerfile](Dockerfile)
- [docker-compose.yml](docker-compose.yml)
- [README.md](README.md#-docker--ejecución)

### Selectors HTML
- [TECHNICAL_NOTES.md](TECHNICAL_NOTES.md#5-selectors-probados)
- [README.md](README.md#-selectors-y-parsing)

### Paginación
- [scraper.js](scraper.js) líneas 350-400
- [README.md](README.md#soporte-de-paginación)

### Logging
- [scraper.js](scraper.js) líneas 50-100
- [README.md](README.md#-logging)

### Integración n8n
- [ADVANCED_N8N_INTEGRATION.md](ADVANCED_N8N_INTEGRATION.md)
- [README.md](README.md#-integración-con-n8n)
- [n8n-workflow-example.json](n8n-workflow-example.json)

### Rate limiting y ética
- [scraper.js](scraper.js) líneas 220-260
- [README.md](README.md#seguridad-y-ética)
- [TECHNICAL_NOTES.md](TECHNICAL_NOTES.md#12-futuros-mejoras-posibles)

### Edge cases
- [TECHNICAL_NOTES.md](TECHNICAL_NOTES.md#8-edge-cases-encontrados)
- [README.md](README.md#-robustez-y-edge-cases)
- [scraper.js](scraper.js) líneas 280-320

### Testing
- [TECHNICAL_NOTES.md](TECHNICAL_NOTES.md#13-testing-recomendado)
- [README.md](README.md#-testing)
- [QUICK_START.md](QUICK_START.md#-casos-de-uso-búsqueda-en-n8n)

## 📊 Estadísticas de documentación

- **Total de archivos**: 19
- **Líneas de código**: ~500 (scraper.js)
- **Documentación**: 4 archivos markdown (~4000 líneas)
- **Scripts**: 5 scripts de utilidad
- **Ejemplos**: 2 templates JSON

## 🔗 Referencias internas

### Dentro de README.md
- [Configuración](README.md#-configuración)
- [Docker](README.md#-docker--ejecución)
- [Integración n8n](README.md#-integración-con-n8n)
- [Selectors](README.md#-selectors-y-parsing)
- [Troubleshooting](README.md#-troubleshooting)

### Dentro de QUICK_START.md
- [5 minutos setup](QUICK_START.md#-5-minutos-de-setup)
- [Docker](QUICK_START.md#-opción-a-usar-docker-recomendado)
- [Local](QUICK_START.md#-opción-b-local-con-nodejs)
- [Troubleshooting](QUICK_START.md#-troubleshooting-rápido)

### Dentro de TECHNICAL_NOTES.md
- [Estructura OPAC](TECHNICAL_NOTES.md#1-estructura-del-opac)
- [Problemas encontrados](TECHNICAL_NOTES.md#4-problemas-encontrados)
- [Selectors](TECHNICAL_NOTES.md#5-selectors-probados)
- [Edge cases](TECHNICAL_NOTES.md#8-edge-cases-encontrados)

## 💡 Tips de lectura

- **Impaciente**: Leer QUICK_START.md + ejemplo_result.json
- **Técnico**: Leer TECHNICAL_NOTES.md + scraper.js
- **DevOps**: Leer README.md Docker section + Dockerfile
- **Integración**: Leer ADVANCED_N8N_INTEGRATION.md + n8n-workflow-example.json
- **Completo**: Leer todo en orden alfabético

## 🎓 Nivel de experiencia requerida

| Documento | Principiante | Intermedio | Avanzado |
|-----------|-------------|-----------|----------|
| QUICK_START.md | ✓ | ✓ | ✓ |
| README.md | ✓ | ✓ | ✓ |
| Dockerfile | | ✓ | ✓ |
| scraper.js | | ✓ | ✓ |
| TECHNICAL_NOTES.md | | ✓ | ✓ |
| ADVANCED_N8N_INTEGRATION.md | | | ✓ |

## 📝 Cómo usar esta documentación

1. **Encuentra tu caso de uso** arriba ↑
2. **Lee los documentos recomendados**
3. **Busca secciones específicas** usando los links
4. **Ejecuta ejemplos** de QUICK_START.md o README.md
5. **Revisa troubleshooting** si hay problemas

## 🚀 Próximos pasos después de leer

1. `cp .env.example .env` - Copiar configuración
2. `docker build -t opac-univalle-scraper .` - Construir imagen
3. `docker run --rm -e SEARCH_QUERY="calculo" -v ./data:/data opac-univalle-scraper` - Ejecutar
4. `cat ./data/results.json | jq '.'` - Ver resultados

---

**¿Pregunta frecuente?** Busca en [README.md](README.md#-troubleshooting) sección Troubleshooting.

**¿Quieres contribuir?** Lee [PROJECT_SUMMARY.md](PROJECT_SUMMARY.md#-próximas-mejoras-posibles).

**¿Necesitas ayuda?** Revisa [QUICK_START.md](QUICK_START.md#-help) sección Help.
