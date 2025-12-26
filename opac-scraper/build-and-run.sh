#!/bin/bash
# build-and-run.sh - Script auxiliar para construir y ejecutar el scraper

set -e

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Defaults
SEARCH_QUERY="${1:-calculo}"
MAX_PAGES="${2:-3}"
HEADLESS="${3:-true}"
OUTPUT_DIR="./data"

echo -e "${GREEN}=== OPAC Univalle Scraper ===${NC}"
echo -e "${YELLOW}Búsqueda: ${SEARCH_QUERY}${NC}"
echo -e "${YELLOW}Máximo de páginas: ${MAX_PAGES}${NC}"
echo -e "${YELLOW}Modo headless: ${HEADLESS}${NC}"

# Crear directorio de datos si no existe
mkdir -p "$OUTPUT_DIR"

# Construir imagen
echo -e "${YELLOW}Construyendo imagen Docker...${NC}"
docker build -t opac-univalle-scraper:latest . || {
  echo -e "${RED}Error construyendo imagen${NC}"
  exit 1
}

echo -e "${GREEN}✓ Imagen construida${NC}"

# Ejecutar container
echo -e "${YELLOW}Ejecutando scraper...${NC}"
docker run --rm \
  -e SEARCH_QUERY="$SEARCH_QUERY" \
  -e MAX_PAGES="$MAX_PAGES" \
  -e HEADLESS="$HEADLESS" \
  -v "$(pwd)/$OUTPUT_DIR:/data" \
  opac-univalle-scraper:latest

echo -e "${GREEN}✓ Scraper completado${NC}"

# Mostrar resultados
if [ -f "$OUTPUT_DIR/results.json" ]; then
  echo -e "${GREEN}=== RESULTADOS ===${NC}"
  cat "$OUTPUT_DIR/results.json" | jq '.'
  
  TOTAL=$(jq '.total_results' "$OUTPUT_DIR/results.json")
  echo -e "${GREEN}✓ Total de resultados: ${TOTAL}${NC}"
else
  echo -e "${RED}✗ No se generó archivo de resultados${NC}"
  exit 1
fi
