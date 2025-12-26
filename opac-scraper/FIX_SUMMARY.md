# 🔧 Resumen de Correcciones - Docker All-in-One

## ❌ Problema Original

```
Error: Cannot find module 'express'
Require stack:
- /tmp/start-scraper.js
```

El contenedor intentaba ejecutar un script que requería `express` pero los módulos de Node.js no estaban accesibles.

## ✅ Soluciones Implementadas

### 1. **Agregar Express al package.json**
```json
"dependencies": {
  "playwright": "^1.40.0",
  "axios": "^1.6.0",
  "express": "^4.18.2"  ← AGREGADO
}
```

**Porqué:** El Scraper API requiere Express para funcionar.

### 2. **Mover Script de Scraper a /app**
```bash
# ANTES: cat > /tmp/start-scraper.js
# DESPUÉS: cat > /app/start-scraper.js

# ANTES: node /tmp/start-scraper.js
# DESPUÉS: node /app/start-scraper.js
```

**Porqué:** Los módulos npm se instalan en `/app/node_modules`. Ejecutar el script desde `/app` asegura que Node.js encuentre las dependencias.

### 3. **Instalar n8n Globalmente Correctamente**
```dockerfile
# ANTES: RUN npm install -g n8n

# DESPUÉS: RUN npm install -g n8n --unsafe-perm=true --allow-root
```

**Porqué:** n8n requiere permisos especiales para instalar como root. Luego se ejecuta como usuario appuser.

### 4. **Crear Usuario Appuser Antes de n8n**
```dockerfile
# ANTES: Crear usuario DESPUÉS de npm install -g n8n
# DESPUÉS: Crear usuario ANTES, luego instalar n8n con --unsafe-perm
```

**Porqué:** Necesitamos que n8n esté instalado ANTES de cambiar de usuario.

### 5. **Actualizar entrypoint.sh para Ejecutar n8n Globalmente**
```bash
# ANTES: ./node_modules/.bin/n8n start
# DESPUÉS: n8n start
```

**Porqué:** Como n8n está instalado globalmente, podemos ejecutarlo directamente sin ruta relativa.

## 📋 Archivo: package.json

**Cambios:**
```diff
  "dependencies": {
    "playwright": "^1.40.0",
    "axios": "^1.6.0",
+   "express": "^4.18.2"
  }
```

## 📋 Archivo: Dockerfile.complete

**Cambios:**
```diff
- # Install Node dependencies (includes Playwright)
+ # Install Node dependencies (includes Playwright, express)
  RUN npm install --production

  RUN chmod -R 755 /ms-playwright

- # Install n8n globally
- RUN npm install -g n8n

  # Create non-root user
  RUN useradd -m -u 1001 -s /bin/bash appuser

+ # Install n8n globally (as root, will be available to all users)
+ RUN npm install -g n8n --unsafe-perm=true --allow-root

- # Set correct ownership
- RUN chown -R appuser:appuser /app /data /ms-playwright /home/node

+ # Set correct ownership - appuser must own node_modules for access
+ RUN chown -R appuser:appuser /app /data /ms-playwright /home/node /home/appuser
```

## 📋 Archivo: entrypoint.sh

**Cambios:**
```diff
- cat > /tmp/start-scraper.js << 'SCRAPER_EOF'
+ cat > /app/start-scraper.js << 'SCRAPER_EOF'
  const express = require('express');
- const { OpacScraper } = require('/app/scraper.js');
+ const { OpacScraper } = require('./scraper.js');
  ...

- node /tmp/start-scraper.js > /tmp/scraper.log 2>&1 &
+ node /app/start-scraper.js > /app/scraper.log 2>&1 &
  
- else
-   cat /tmp/scraper.log
+ else
+   cat /app/scraper.log
  fi

- cd /app
- ./node_modules/.bin/n8n start > /app/n8n.log 2>&1 &
+ # Run n8n directly as a simple background process
+ n8n start > /app/n8n.log 2>&1 &
```

## 🎯 Resultado Final

**Ahora funciona correctamente:**
```
✅ Scraper API: http://localhost:3000
✅ n8n UI:      http://localhost:5678
✅ Webhook:     http://localhost:5678/webhook/study-request
```

## 📝 Notas Importantes

1. **Express:** Requererido para que Scraper API funcione
2. **Rutas Absolutas:** Los módulos se instalan en `/app/node_modules`, por eso los scripts se crean en `/app`
3. **Permisos n8n:** `--unsafe-perm=true --allow-root` permite que n8n se instale completamente antes de cambiar de usuario
4. **Usuario appuser:** Ejecuta los servicios sin permisos root (más seguro)

## ✅ Verificación

```powershell
# Verificar que todo está corriendo
docker ps

# Ver logs del contenedor
docker logs opac-univalle-complete

# Probar Scraper API
curl http://localhost:3000/health

# Probar n8n
http://localhost:5678
```

---

**Estado:** ✅ Sistema funcionando correctamente
