"""
Ejemplo: Batch scraper - procesar múltiples búsquedas
Este script ejecuta el scraper para varias palabras clave
y consolida los resultados.
"""

import subprocess
import json
import os
from datetime import datetime
from pathlib import Path

# Configuración
QUERIES = [
    "cálculo",
    "física",
    "química",
    "programación",
    "ingeniería",
    "historia"
]

MAX_PAGES = 3
OUTPUT_DIR = Path("./batch_results")

def run_scraper(query):
    """Ejecuta el scraper para una búsqueda específica"""
    
    print(f"\n{'='*50}")
    print(f"Buscando: {query}")
    print('='*50)
    
    env = os.environ.copy()
    env.update({
        'SEARCH_QUERY': query,
        'MAX_PAGES': str(MAX_PAGES),
        'OUTPUT_PATH': str(OUTPUT_DIR / f"results_{query}.json")
    })
    
    result = subprocess.run(
        ['docker', 'run', '--rm',
         '-e', f'SEARCH_QUERY={query}',
         '-e', f'MAX_PAGES={MAX_PAGES}',
         '-v', f'{OUTPUT_DIR.absolute()}:/data',
         'opac-univalle-scraper:latest'],
        capture_output=True,
        text=True,
        env=env
    )
    
    if result.returncode != 0:
        print(f"ERROR: {result.stderr}")
        return None
    
    return json.loads(result.stdout.split('\n')[-2])

def consolidate_results():
    """Consolida todos los resultados en un JSON"""
    
    consolidated = {
        "timestamp": datetime.now().isoformat(),
        "total_queries": len(QUERIES),
        "batch_results": []
    }
    
    for result_file in sorted(OUTPUT_DIR.glob("results_*.json")):
        with open(result_file, 'r') as f:
            data = json.load(f)
            consolidated["batch_results"].append(data)
    
    # Guardar resultado consolidado
    output_file = OUTPUT_DIR / "consolidated_results.json"
    with open(output_file, 'w') as f:
        json.dump(consolidated, f, indent=2, ensure_ascii=False)
    
    return consolidated

def main():
    # Crear directorio de salida
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    
    print("\n" + "="*50)
    print("BATCH SCRAPER - OPAC UNIVALLE")
    print("="*50)
    print(f"Procesando {len(QUERIES)} búsquedas...")
    print(f"Máximo de páginas por búsqueda: {MAX_PAGES}")
    print(f"Directorio de salida: {OUTPUT_DIR.absolute()}")
    
    results = []
    for query in QUERIES:
        try:
            result = run_scraper(query)
            if result:
                results.append(result)
                print(f"✓ Búsqueda completada: {result['total_results']} resultados")
        except Exception as e:
            print(f"✗ Error en búsqueda: {e}")
    
    # Consolidar resultados
    print(f"\nConsolidando resultados...")
    consolidated = consolidate_results()
    
    print(f"\n{'='*50}")
    print("RESUMEN FINAL")
    print('='*50)
    print(f"Búsquedas completadas: {len(results)}")
    
    total_results = sum(r.get('total_results', 0) for r in results)
    print(f"Total de libros encontrados: {total_results}")
    
    print(f"\nResultados consolidados: {OUTPUT_DIR / 'consolidated_results.json'}")
    
    # Mostrar estadísticas por búsqueda
    print(f"\nEstadísticas por búsqueda:")
    print("-" * 50)
    for result in consolidated["batch_results"]:
        print(f"  {result['query']:<20} → {result['total_results']:>3} resultados (páginas: {result['pages_scraped']})")

if __name__ == "__main__":
    main()
