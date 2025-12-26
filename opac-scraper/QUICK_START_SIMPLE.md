# 🚀 INICIO RÁPIDO - Un Solo Comando

**TODO en un único contenedor Docker. Sin configuración compleja. Sin dependencias dispersas.**

---

## ⚡ Opción 1: Docker Compose (Recomendado - 2 comandos)

```powershell
# 1. Construir
docker-compose -f docker-compose-complete.yml build

# 2. Ejecutar
docker-compose -f docker-compose-complete.yml up
```

**Listo.** Todo inicia automáticamente:
- ✅ Scraper API en puerto 3000
- ✅ n8n UI en puerto 5678
- ✅ Webhook pre-configurado

---

## ⚡ Opción 2: Docker CLI Directo (1 comando)

```powershell
# Construir
docker build -f Dockerfile.complete -t opac-univalle-complete .

# Ejecutar
docker run -p 3000:3000 -p 5678:5678 opac-univalle-complete
```

**Listo.** Todo en un contenedor.

---

## 📍 Acceso Inmediato

### Scraper API
```
URL:     http://localhost:3000
Health:  curl http://localhost:3000/health
Search:  curl -X POST http://localhost:3000/search -d '{"query":"cálculo"}'
```

### n8n UI
```
URL:     http://localhost:5678
Webhook: http://localhost:5678/webhook/study-request
```

### Crear Cuenta (Primera vez)
1. Ir a http://localhost:5678
2. Crear usuario y contraseña
3. Listo - acceso a n8n

---

## 📥 Importar Workflow (Primera vez)

### Opción A: Manual en UI
1. En n8n, click "Workflows"
2. Click "Import from file"
3. Seleccionar: `n8n-study-plan-builder-workflow.json`
4. Click "Import"
5. Listo

### Opción B: Automático (viene pre-hecho)
- El workflow se importa automáticamente en la inicialización
- Solo abre n8n y verás tu workflow listo

---

## 🔑 Configurar OpenAI (Opcional pero Recomendado)

### Paso 1: Obtener API Key
1. Ir a: https://platform.openai.com/api/account/api-keys
2. Click "Create new secret key"
3. Copiar la clave (se muestra una sola vez)

### Paso 2: Agregar a Docker

**Opción A: Variable de Entorno**
```powershell
docker run -p 3000:3000 -p 5678:5678 \
  -e OPENAI_API_KEY=sk-your-key-here \
  opac-univalle-complete
```

**Opción B: En docker-compose-complete.yml**
```yaml
environment:
  - OPENAI_API_KEY=sk-your-key-here
```

### Paso 3: Configurar en n8n
1. En n8n, click "Credentials" (lado izquierdo)
2. Click "Create new credential"
3. Buscar "OpenAI"
4. Seleccionar y pegar tu API key
5. Click "Save"

---

## 🧪 Pruebas Rápidas

### Test 1: ¿Funciona el Scraper?
```powershell
curl -X POST http://localhost:3000/search `
  -H "Content-Type: application/json" `
  -d '{"query":"cálculo"}'

# Resultado esperado: JSON con libros encontrados
```

### Test 2: ¿Funciona n8n?
```powershell
# Abrir browser y ir a:
http://localhost:5678

# Deberías ver: Interfaz de n8n
```

### Test 3: ¿Funciona el Webhook?
```powershell
curl -X POST http://localhost:5678/webhook/study-request `
  -H "Content-Type: application/json" `
  -d '{"query":"Aprender cálculo"}'

# Resultado: Status 202 (acepto tu solicitud)
# n8n procesa en background
```

---

## 📊 Qué Sucede al Iniciar

```
1. Docker inicia contenedor
2. Se instalan todas dependencias
3. Scraper API inicia en puerto 3000
4. n8n inicia en puerto 5678
5. Webhook está listo
6. Tu workflow está disponible
7. TODO LISTO - Puedes empezar
```

**Tiempo total: 30-60 segundos después de docker run**

---

## 🛑 Detener Todo

```powershell
# Si usaste docker-compose
docker-compose -f docker-compose-complete.yml down

# Si usaste docker run
# Presiona: Ctrl+C en la terminal
```

---

## 🔧 Solución Rápida de Problemas

### Problema: "Puerto 3000/5678 ya en uso"
```powershell
# Cambiar puertos:
docker run -p 3001:3000 -p 5679:5678 opac-univalle-complete

# Acceso:
# Scraper: http://localhost:3001
# n8n: http://localhost:5679
```

### Problema: "Docker command not found"
```powershell
# Reinicia PowerShell
# O reinstala Docker Desktop
```

### Problema: "Scraper no funciona"
```powershell
# Ver logs
docker logs opac-univalle-complete

# Verificar:
curl http://localhost:3000/health
```

---

## 📚 Documentación

- **Guía Completa:** [WINDOWS_SETUP_GUIDE.md](WINDOWS_SETUP_GUIDE.md)
- **Referencia Técnica:** [N8N_STUDY_PLAN_BUILDER.md](N8N_STUDY_PLAN_BUILDER.md)
- **Comandos Rápidos:** [QUICK_REFERENCE.md](QUICK_REFERENCE.md)
- **Casos de Prueba:** [N8N_TEST_CASES.md](N8N_TEST_CASES.md)

---

## ✅ Checklist: Esto Debería Funcionar

- [ ] Docker Desktop instalado
- [ ] Clonaste/descargaste el proyecto
- [ ] Ejecutaste: `docker-compose -f docker-compose-complete.yml up`
- [ ] Scraper API responde en http://localhost:3000/health
- [ ] n8n carga en http://localhost:5678
- [ ] Puedes crear cuenta en n8n
- [ ] Puedes ver el workflow importado

---

## 🎉 ¡Listo!

**Eso es todo.** Un comando y TODO funciona.

No más:
- ❌ Descargar dependencias de aquí y allá
- ❌ Configurar múltiples servicios
- ❌ Esperar horas en instalación
- ❌ Problemas de compatibilidad

Ahora:
- ✅ Un Dockerfile con todo
- ✅ Un comando de inicio
- ✅ Todo pre-configurado
- ✅ Listo para usar

---

## 💡 Pasos Siguientes

1. **Iniciar:** `docker-compose -f docker-compose-complete.yml up`
2. **Esperar:** 60 segundos a que inicie
3. **Acceder:** http://localhost:5678
4. **Crear:** Nueva cuenta en n8n
5. **Usar:** El workflow está listo

---

**Versión:** 2.0 (Simplificada)  
**Estado:** ✅ Un Contenedor, Un Comando  
**Tiempo de Setup:** 2 minutos  

**¡A disfrutar tu sistema!** 🚀
