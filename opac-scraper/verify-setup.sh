#!/bin/bash
# Script para verificación rápida del setup

echo "======================================"
echo "OPAC Univalle Scraper - Verificación"
echo "======================================"

# Verificar Node.js
if command -v node &> /dev/null; then
    echo "✓ Node.js: $(node --version)"
else
    echo "✗ Node.js no instalado"
    exit 1
fi

# Verificar npm
if command -v npm &> /dev/null; then
    echo "✓ npm: $(npm --version)"
else
    echo "✗ npm no instalado"
    exit 1
fi

# Verificar Docker
if command -v docker &> /dev/null; then
    echo "✓ Docker: $(docker --version)"
else
    echo "✗ Docker no instalado"
    exit 1
fi

# Verificar archivos esenciales
echo ""
echo "Verificando archivos..."

FILES=(
    "package.json"
    "scraper.js"
    "Dockerfile"
    "docker-compose.yml"
    ".env.example"
    "README.md"
)

for file in "${FILES[@]}"; do
    if [ -f "$file" ]; then
        echo "✓ $file"
    else
        echo "✗ $file faltante"
    fi
done

# Verificar dependencias Node.js
echo ""
echo "Verificando dependencias..."

if [ -d "node_modules" ]; then
    echo "✓ node_modules existe"
else
    echo "⚠ node_modules no existe - ejecutar: npm install"
fi

# Verificar .env
if [ -f ".env" ]; then
    echo "✓ .env configurado"
    QUERY=$(grep SEARCH_QUERY .env | cut -d= -f2)
    echo "  SEARCH_QUERY: $QUERY"
else
    echo "⚠ .env no existe - copiar desde .env.example"
fi

# Intentar conectar a OPAC
echo ""
echo "Verificando conectividad..."

if curl -s -I https://opac.univalle.edu.co/cgi-olib/ | grep -q "200\|301\|302"; then
    echo "✓ OPAC Univalle accesible"
else
    echo "✗ No se puede alcanzar OPAC (verificar conexión/VPN)"
fi

echo ""
echo "======================================"
echo "Verificación completada"
echo "======================================"

echo ""
echo "Próximos pasos:"
echo "1. cp .env.example .env"
echo "2. Editar .env con tus variables"
echo "3. npm install (si no lo hiciste)"
echo "4. npm start (para ejecutar localmente)"
echo "   o"
echo "5. docker build -t opac-univalle-scraper ."
echo "6. docker run --rm -e SEARCH_QUERY='calculo' -v ./data:/data opac-univalle-scraper"
