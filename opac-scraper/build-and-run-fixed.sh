#!/bin/bash
# Script mejorado con soporte para troubleshooting y opciones avanzadas

set -e

# Colores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Configuración
SEARCH_QUERY="${1:-calculo}"
DOCKER_FILE="${2:-Dockerfile}"
OUTPUT_DIR="./data"
IMAGE_NAME="opac-univalle-scraper"

# Funciones
print_header() {
    echo -e "${CYAN}╔════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║ OPAC UNIVALLE SCRAPER - Build & Run ${NC}                    ${CYAN}║${NC}"
    echo -e "${CYAN}╚════════════════════════════════════════════════════════════╝${NC}"
}

print_step() {
    echo -e "${YELLOW}→ $1${NC}"
}

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

check_requirements() {
    print_step "Verificando requisitos..."
    
    if ! command -v docker &> /dev/null; then
        print_error "Docker no encontrado"
        echo "Descarga desde: https://www.docker.com/products/docker-desktop"
        return 1
    fi
    
    local docker_version=$(docker --version)
    print_success "Docker: $docker_version"
    return 0
}

clean_docker() {
    print_step "Limpiando recursos Docker viejos..."
    
    if docker system prune -a --volumes -f &> /dev/null; then
        print_success "Docker limpiado"
        return 0
    else
        print_error "Error limpiando Docker"
        return 1
    fi
}

build_image() {
    local dockerfile="$1"
    local variant=$(basename "$dockerfile" | sed 's/Dockerfile/Standard/' | sed 's/Dockerfile.alpine/Alpine/')
    
    print_step "Construyendo imagen Docker ($variant)..."
    print_step "Dockerfile: $dockerfile"
    
    if docker build -f "$dockerfile" -t "$IMAGE_NAME:latest" . &> /tmp/docker_build.log; then
        print_success "Imagen construida exitosamente"
        return 0
    else
        print_error "Error en construcción de imagen"
        echo ""
        echo -e "${RED}Últimas líneas del error:${NC}"
        tail -20 /tmp/docker_build.log | sed 's/^/  /'
        echo ""
        echo -e "${YELLOW}Troubleshooting:${NC}"
        echo "1. Intenta con versión Alpine: ./build-and-run.sh 'calculo' Dockerfile.alpine"
        echo "2. Limpia Docker: docker system prune -a --volumes"
        echo "3. Ver detalles: DOCKER_TROUBLESHOOTING.md"
        return 1
    fi
}

run_scraper() {
    local query="$1"
    
    print_step "Ejecutando búsqueda: $query"
    
    # Crear directorio si no existe
    mkdir -p "$OUTPUT_DIR"
    
    # Obtener ruta absoluta
    local abs_output_dir="$(cd "$OUTPUT_DIR" && pwd)"
    
    if docker run --rm \
        -e "SEARCH_QUERY=$query" \
        -v "$abs_output_dir:/data" \
        "$IMAGE_NAME:latest"; then
        print_success "Búsqueda completada"
        return 0
    else
        print_error "Error en búsqueda"
        return 1
    fi
}

show_results() {
    local result_file="$OUTPUT_DIR/results.json"
    
    if [ ! -f "$result_file" ]; then
        print_error "Archivo de resultados no encontrado"
        return 1
    fi
    
    echo ""
    echo -e "${CYAN}╔════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║ RESULTADOS ${NC}                                              ${CYAN}║${NC}"
    echo -e "${CYAN}╚════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    # Usar jq si está disponible, sino usar cat
    if command -v jq &> /dev/null; then
        echo "Estado: $(jq -r '.status' "$result_file")"
        echo "Búsqueda: $(jq -r '.query' "$result_file")"
        echo "Total de resultados: $(jq -r '.total_results' "$result_file")"
        echo "Páginas scrapeadas: $(jq -r '.pages_scraped' "$result_file")"
        echo "Timestamp: $(jq -r '.timestamp' "$result_file")"
        
        local result_count=$(jq -r '.results | length' "$result_file")
        
        if [ "$result_count" -gt 0 ]; then
            echo ""
            echo -e "${YELLOW}Primeros 3 resultados:${NC}"
            jq -r '.results[0:3][] | "\n  Título: \(.title)\n  Autores: \(.authors)\n  Año: \(.year)\n  ISBN: \(.isbn)\n  Ejemplares: \(.copies)"' "$result_file"
        fi
    else
        # Fallback si jq no está disponible
        cat "$result_file" | head -50
    fi
    
    echo ""
    echo -e "${CYAN}Archivo completo: $result_file${NC}"
}

# Main execution
print_header

echo ""
echo -e "${CYAN}Parámetros:${NC}"
echo "  Búsqueda: $SEARCH_QUERY"
echo "  Dockerfile: $DOCKER_FILE"
echo ""

# Verificar requisitos
if ! check_requirements; then
    exit 1
fi

# Construir imagen
if ! build_image "$DOCKER_FILE"; then
    echo ""
    echo -e "${YELLOW}Opciones:${NC}"
    echo "1. Intenta limpiando: docker system prune -a --volumes"
    echo "2. Intenta con Alpine: ./build-and-run.sh 'calculo' Dockerfile.alpine"
    echo "3. Ve DOCKER_TROUBLESHOOTING.md para más opciones"
    exit 1
fi

# Ejecutar scraper
if ! run_scraper "$SEARCH_QUERY"; then
    exit 1
fi

# Mostrar resultados
show_results

print_success "Script completado exitosamente!"
echo ""
echo -e "${YELLOW}Próximos pasos:${NC}"
echo "  • Ver documentación: README.md"
echo "  • Otra búsqueda: ./build-and-run.sh 'término'"
echo "  • Integración n8n: ADVANCED_N8N_INTEGRATION.md"
