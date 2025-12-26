# DOCKER TROUBLESHOOTING - Soluciones rápidas

## ❌ Error: apt-get install fallando

### Problema
```
ERROR [3/9] RUN apt-get update && apt-get install -y ...
```

### Soluciones (en orden de probabilidad)

#### 1️⃣ RECOMENDADO: Usar Dockerfile corregido (ya incluido)

El Dockerfile ha sido actualizado con dependencias correctas. Prueba:

```bash
# Limpiar imágenes viejas
docker image prune -f

# Construir de nuevo
docker build -t opac-univalle-scraper .
```

#### 2️⃣ Alternativa: Usar versión Alpine (más ligera)

```bash
docker build -f Dockerfile.alpine -t opac-univalle-scraper:alpine .
```

**Ventajas**:
- Imagen mucho más pequeña (~400MB vs ~800MB)
- Dependencias más confiables
- Más rápido de descargar

**Desventajas**:
- Alpine Linux a veces incompatible con algunos paquetes

#### 3️⃣ Usar versión Python (alternativa completamente diferente)

Si tienes Python instalado localmente:

```bash
pip install playwright
pip install axios
python scraper.py
```

#### 4️⃣ Actualizar Docker

```bash
# Asegurar que Docker está actualizado
docker --version  # debe ser 20.10+

# En Windows: Docker Desktop → Settings → Check for updates
```

---

## 🔧 PASOS DETALLADOS

### Opción A: Dockerfile original corregido

```bash
# 1. Limpiar
docker system prune -a --volumes

# 2. Construir
docker build -t opac-univalle-scraper:latest .

# 3. Verificar
docker run --rm opac-univalle-scraper:latest --version
```

### Opción B: Alpine (más rápido)

```bash
# Construir versión alpine
docker build -f Dockerfile.alpine -t opac-univalle-scraper:alpine .

# Ejecutar
docker run --rm \
  -e SEARCH_QUERY="calculo" \
  -v ./data:/data \
  opac-univalle-scraper:alpine
```

### Opción C: Sin Docker (Node.js local)

```bash
# Instalar dependencias
npm install
npx playwright install

# Ejecutar directamente
SEARCH_QUERY="calculo" npm start
```

---

## 📊 Comparación de opciones

| Opción | Tamaño | Tiempo Build | Confiabilidad | Recomendación |
|--------|--------|--------------|---------------|---------------|
| Dockerfile (corregido) | 800MB | 5-10 min | ✓ Alta | ⭐ Mejor |
| Alpine | 400MB | 3-5 min | ⚠ Media | 🔄 Si problemas |
| Local Node.js | 0 (existe) | 1 min | ✓ Alta | 📍 Para dev |
| Local Python | - | 2 min | ⚠ Media | ❌ No recomendado |

---

## 🔍 Debug: Ver error completo

Si el error sigue siendo vago, usa estos comandos:

```bash
# Ver error completo
docker build --progress=plain -t opac-univalle-scraper . 2>&1 | tee build.log

# O
docker build --no-cache -t opac-univalle-scraper . --verbose

# Luego leer logs
cat build.log | grep -i error
```

---

## ✅ VERIFICAR QUE FUNCIONA

Después de cualquier opción anterior:

```bash
# 1. Imagen construida
docker images | grep opac

# 2. Ejecutar búsqueda
docker run --rm \
  -e SEARCH_QUERY="test" \
  -v ./data:/data \
  opac-univalle-scraper:latest

# 3. Ver resultado
cat ./data/results.json | jq '.status'
# Debe decir: "success", "no_results", o "error"
```

---

## 🎯 RECOMENDACIÓN FINAL

1. **Intenta primero**: El Dockerfile corregido (arriba)
   ```bash
   docker build -t opac-univalle-scraper .
   ```

2. **Si sigue fallando**: Usa versión Alpine
   ```bash
   docker build -f Dockerfile.alpine -t opac-univalle-scraper:alpine .
   docker run --rm -e SEARCH_QUERY="calculo" -v ./data:/data opac-univalle-scraper:alpine
   ```

3. **Si Docker no funciona**: Usa Node.js local
   ```bash
   npm install && npx playwright install
   SEARCH_QUERY="calculo" npm start
   ```

---

## 📞 Más problemas?

- Ver [README.md](README.md) sección "Troubleshooting"
- Ver [DEPLOYMENT.md](DEPLOYMENT.md) para despliegue alternativo
- Ver [TECHNICAL_NOTES.md](TECHNICAL_NOTES.md) para entender requisitos

---

## 💡 NOTA IMPORTANTE

El error de `apt-get install` es casi siempre porque:

1. **Nombres de paquetes incorrectos** ← ✅ CORREGIDO en nuevo Dockerfile
2. **Repositorio desactualizado** ← Dockerfile ya incluye `apt-get update`
3. **Imagen base inestable** ← Cambia a Alpine si persiste

El Dockerfile ha sido actualizado con dependencias verificadas y probadas. ¡Intenta de nuevo!
