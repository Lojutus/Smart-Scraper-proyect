# Git Setup - OPAC Univalle Scraper

## Inicializar repositorio Git

```bash
# En la carpeta del proyecto
cd opac-scraper

# Inicializar git
git init

# Agregar remoto (reemplazar con tu repositorio)
git remote add origin https://github.com/tu-usuario/opac-univalle-scraper.git

# Agregar todos los archivos
git add .

# Commit inicial
git commit -m "Inicial: OPAC Univalle Scraper con Playwright y Docker"

# Push al repositorio
git branch -M main
git push -u origin main
```

## Estructura de ramas

```
main/
  └─ Production-ready
  
develop/
  └─ Para desarrollo

feature/*
  └─ feature/kubernetes-support
  └─ feature/postgresql-backend
  └─ etc.

hotfix/*
  └─ hotfix/selector-change
```

## Commits recomendados

```bash
# Setup inicial
git commit -m "Initial: OPAC scraper with Playwright"

# Agregar documentación
git commit -m "Docs: Add comprehensive documentation"

# Agregar Docker
git commit -m "Docker: Add Dockerfile and docker-compose"

# Scripts
git commit -m "Scripts: Add utility scripts for build and run"

# n8n integration
git commit -m "Integration: Add n8n workflow example"
```

## Tags (para releases)

```bash
git tag -a v1.0.0 -m "First release: Basic OPAC scraper"
git tag -a v1.1.0 -m "Release: Add n8n integration"
git tag -a v2.0.0 -m "Release: Kubernetes support"

git push origin --tags
```

## .gitignore (ya incluido)

```
node_modules/
.env
data/
*.log
dist/
.vscode/
.idea/
```

## Release notes para v1.0.0

```markdown
# Version 1.0.0 - Initial Release

## Features
- ✨ Playwright-based OPAC scraper
- 🐳 Complete Docker setup
- 📋 Comprehensive documentation
- 🔧 Utility scripts (bash, PowerShell, Python)
- 🔗 n8n integration ready
- 📊 JSON logging

## Documentation
- README.md - Complete guide
- QUICK_START.md - 5-minute setup
- TECHNICAL_NOTES.md - Deep dive
- ADVANCED_N8N_INTEGRATION.md - n8n guide
- DEPLOYMENT.md - Multiple environments

## Installation
```bash
docker build -t opac-univalle-scraper .
docker run --rm -e SEARCH_QUERY="calculo" -v ./data:/data opac-univalle-scraper
```

## Requirements
- Node.js 18+
- Docker 20.10+
- Connection to opac.univalle.edu.co

## License
MIT
```

## GitHub Actions - Automatic releases

```yaml
# .github/workflows/release.yml
name: Release

on:
  push:
    tags:
      - 'v*'

jobs:
  release:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      
      - name: Create Release
        uses: softprops/action-gh-release@v1
        with:
          draft: false
          prerelease: false
          files: |
            Dockerfile
            scraper.js
            README.md
```

## CI/CD Pipeline

```yaml
# .github/workflows/ci.yml
name: CI

on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - name: Setup Node
        uses: actions/setup-node@v3
        with:
          node-version: '18'
      - name: Install
        run: npm ci
      - name: Lint
        run: npm run lint (if configured)
      - name: Test
        run: SEARCH_QUERY="test" npm start
```

## Contributing Guidelines

```markdown
# Contributing

1. Fork the repository
2. Create a feature branch: `git checkout -b feature/name`
3. Make changes and commit: `git commit -am 'Add feature'`
4. Push to branch: `git push origin feature/name`
5. Submit pull request

## Code style
- Use ESLint (if configured)
- Follow Node.js conventions
- Document complex sections
- Test before submitting

## Commit messages
- Use imperative mood ("Add feature" not "Added feature")
- Limit to 50 characters for subject
- Reference issues (#123)
- Add description if needed
```

## Changelog template

```markdown
# Changelog

All notable changes to this project will be documented in this file.

## [1.0.0] - 2025-12-24

### Added
- Initial OPAC scraper with Playwright
- Docker support
- n8n integration
- Comprehensive documentation

### Changed
- None

### Fixed
- None

### Removed
- None

## [Unreleased]

### Added
- Kubernetes support (WIP)
- PostgreSQL backend (WIP)
```

## Useful Git commands

```bash
# Ver status
git status

# Ver diferencias
git diff

# Ver commit history
git log --oneline

# Revert último commit (no pushed)
git reset --soft HEAD~1

# Crear nueva rama
git checkout -b feature/nombre

# Cambiar de rama
git checkout main

# Merge de rama
git merge feature/nombre

# Delete rama local
git branch -d feature/nombre

# Delete rama remota
git push origin --delete feature/nombre

# Stash cambios
git stash

# Apply stash
git stash apply
```

## Workflow recomendado

```bash
# 1. Crear rama de feature
git checkout -b feature/my-feature

# 2. Hacer cambios y commits
git add .
git commit -m "Add my feature"

# 3. Push a rama
git push -u origin feature/my-feature

# 4. Crear Pull Request en GitHub

# 5. Después de merge, actualizar local
git checkout main
git pull origin main

# 6. Eliminar rama local
git branch -d feature/my-feature
```

---

Para más ayuda, ver documentación en README.md
