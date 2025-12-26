#!/bin/bash
# Script para hacer peticiones al scraper vía Docker Socket API
# Este script demuestra cómo integrar el scraper con n8n

set -e

# Colores
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${GREEN}=== Docker-based OPAC Scraper Integration ===${NC}"

# Configuración
SEARCH_QUERY="${1:-calculo}"
CONTAINER_NAME="opac-$(date +%s)"
DATA_DIR=$(pwd)/data
N8N_WEBHOOK="${2:-}"

# Verificar que Docker esté corriendo
if ! docker ps > /dev/null 2>&1; then
    echo -e "${RED}Error: Docker daemon no está corriendo${NC}"
    exit 1
fi

echo -e "${YELLOW}Búsqueda: ${SEARCH_QUERY}${NC}"
echo -e "${YELLOW}Container: ${CONTAINER_NAME}${NC}"
echo -e "${YELLOW}Directorio de datos: ${DATA_DIR}${NC}"

# Crear directorio de datos
mkdir -p "$DATA_DIR"

# Preparar variables de entorno
ENV_VARS=(
    "-e" "SEARCH_QUERY=$SEARCH_QUERY"
    "-e" "OUTPUT_PATH=/data/results.json"
    "-e" "MAX_PAGES=3"
)

# Agregar webhook si se proporciona
if [ ! -z "$N8N_WEBHOOK" ]; then
    ENV_VARS+=("-e" "N8N_WEBHOOK_URL=$N8N_WEBHOOK")
    echo -e "${YELLOW}Webhook: ${N8N_WEBHOOK}${NC}"
fi

# Ejecutar container
echo -e "${YELLOW}Iniciando container...${NC}"
docker run --rm \
    --name "$CONTAINER_NAME" \
    "${ENV_VARS[@]}" \
    -v "$DATA_DIR:/data" \
    opac-univalle-scraper:latest

# Verificar resultado
if [ -f "$DATA_DIR/results.json" ]; then
    echo -e "${GREEN}✓ Búsqueda completada${NC}"
    
    # Mostrar estadísticas
    RESULTS=$(jq '.total_results' "$DATA_DIR/results.json")
    STATUS=$(jq -r '.status' "$DATA_DIR/results.json")
    PAGES=$(jq '.pages_scraped' "$DATA_DIR/results.json")
    
    echo -e "${GREEN}Estado: ${STATUS}${NC}"
    echo -e "${GREEN}Resultados: ${RESULTS}${NC}"
    echo -e "${GREEN}Páginas: ${PAGES}${NC}"
    
    # Mostrar primeros 2 resultados
    echo -e "\n${YELLOW}Primeros resultados:${NC}"
    jq -r '.results[0:2][] | "\(.title) - \(.authors) (\(.year))"' "$DATA_DIR/results.json"
else
    echo -e "${RED}✗ Error: No se generó results.json${NC}"
    exit 1
fi
