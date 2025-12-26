# DEPLOYMENT GUIDE - OPAC Univalle Scraper

## 🎯 Guía de despliegue en diferentes ambientes

## 📍 Opción 1: Desarrollo local

### Setup
```bash
# Clonar/descargar proyecto
cd opac-scraper

# Instalar dependencias
npm install
npx playwright install chromium

# Configurar
cp .env.example .env
# Editar .env según necesidades
```

### Ejecución
```bash
# Modo normal
npm start

# Modo debug (ver navegador)
HEADLESS=false npm run dev

# Con búsqueda custom
SEARCH_QUERY="término" npm start
```

### Verificación
```bash
# Ver resultado
cat ./data/results.json | jq '.'

# Ver logs
cat ./data/scrape.log | jq '.[] | select(.level=="ERROR")'
```

---

## 🐳 Opción 2: Docker local

### Prerequisitos
- Docker Desktop instalado
- ~2GB RAM disponible

### Construcción
```bash
# Construir imagen
docker build -t opac-univalle-scraper:latest .

# Verificar imagen
docker images | grep opac
```

### Ejecución
```bash
# Búsqueda simple
docker run --rm \
  -e SEARCH_QUERY="calculo" \
  -v $(pwd)/data:/data \
  opac-univalle-scraper:latest

# Con webhook n8n
docker run --rm \
  -e SEARCH_QUERY="calculo" \
  -e N8N_WEBHOOK_URL="http://host.docker.internal:5678/webhook/opac" \
  -v $(pwd)/data:/data \
  opac-univalle-scraper:latest

# Múltiples búsquedas
for q in "calculo" "física" "química"; do
  docker run --rm \
    -e SEARCH_QUERY="$q" \
    -v $(pwd)/data:/data \
    opac-univalle-scraper:latest
done
```

### Monitoreo
```bash
# Ver logs
docker logs <container-id>

# Ver si container está corriendo
docker ps | grep opac

# Limpiar containers viejos
docker container prune -f
```

---

## 🐳 Opción 3: Docker Compose

### Setup
```bash
# Crear archivo de env si no existe
cp .env.example .env.dev

# Editar variables
nano .env.dev
```

### Archivo .env.dev
```bash
SEARCH_QUERY=calculo
MAX_PAGES=3
N8N_WEBHOOK_URL=http://host.docker.internal:5678/webhook/opac
```

### Ejecución
```bash
# Lanzar servicio
docker-compose up opac-scraper

# Con variables custom
SEARCH_QUERY="física" docker-compose up opac-scraper

# En background
docker-compose up -d opac-scraper

# Ver logs
docker-compose logs -f opac-scraper

# Parar
docker-compose down
```

---

## 🌍 Opción 4: Servidor VPS/EC2

### Requisitos
- Ubuntu 20.04+ o similiar
- Docker instalado
- 2GB+ RAM
- Acceso SSH

### Setup en servidor
```bash
# Conectar por SSH
ssh user@your-server.com

# Descargar proyecto
git clone https://github.com/tu-usuario/opac-scraper.git
cd opac-scraper

# Construir imagen (si no está en registry)
docker build -t opac-univalle-scraper:latest .

# O pullear del registry
docker pull your-registry/opac-univalle-scraper:latest
```

### Cron job para búsquedas automáticas
```bash
# Editar crontab
crontab -e

# Agregar (cada 6 horas)
0 */6 * * * cd /home/user/opac-scraper && docker run --rm \
  -e SEARCH_QUERY="calculo" \
  -v $(pwd)/data:/data \
  opac-univalle-scraper:latest >> /var/log/opac-scraper.log 2>&1
```

### Monitoreo con systemd
```bash
# Crear servicio
sudo nano /etc/systemd/system/opac-scraper.service

# Contenido:
[Unit]
Description=OPAC Univalle Scraper
After=docker.service

[Service]
Type=oneshot
ExecStart=/usr/bin/docker run --rm \
  -e SEARCH_QUERY="calculo" \
  -v /data/opac:/data \
  opac-univalle-scraper:latest
User=docker

[Install]
WantedBy=multi-user.target

# Timer (ejecutar cada 6 horas)
sudo nano /etc/systemd/system/opac-scraper.timer

[Unit]
Description=OPAC Scraper Timer
Requires=opac-scraper.service

[Timer]
OnBootSec=1min
OnUnitActiveSec=6h
Persistent=true

[Install]
WantedBy=timers.target

# Habilitar
sudo systemctl enable opac-scraper.timer
sudo systemctl start opac-scraper.timer
```

---

## ☸️ Opción 5: Kubernetes

### Dockerfile multi-stage (optimizado)
Ver Dockerfile existente - ya está optimizado.

### Kubernetes Deployment
```yaml
# deployment.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: opac-scraper
spec:
  replicas: 1
  selector:
    matchLabels:
      app: opac-scraper
  template:
    metadata:
      labels:
        app: opac-scraper
    spec:
      containers:
      - name: scraper
        image: your-registry/opac-univalle-scraper:1.0.0
        env:
        - name: SEARCH_QUERY
          valueFrom:
            configMapKeyRef:
              name: opac-config
              key: search-query
        - name: MAX_PAGES
          value: "3"
        - name: N8N_WEBHOOK_URL
          valueFrom:
            secretKeyRef:
              name: opac-secrets
              key: webhook-url
        volumeMounts:
        - name: data
          mountPath: /data
        resources:
          requests:
            memory: "512Mi"
            cpu: "500m"
          limits:
            memory: "2Gi"
            cpu: "1000m"
      volumes:
      - name: data
        persistentVolumeClaim:
          claimName: opac-pvc
```

### CronJob para búsquedas periódicas
```yaml
# cronjob.yaml
apiVersion: batch/v1
kind: CronJob
metadata:
  name: opac-scraper-cron
spec:
  schedule: "0 */6 * * *"  # Cada 6 horas
  jobTemplate:
    spec:
      template:
        spec:
          containers:
          - name: scraper
            image: your-registry/opac-univalle-scraper:1.0.0
            env:
            - name: SEARCH_QUERY
              value: "calculo"
          restartPolicy: OnFailure
```

### Aplicar manifests
```bash
# ConfigMap
kubectl create configmap opac-config --from-literal=search-query="calculo"

# Secret
kubectl create secret generic opac-secrets \
  --from-literal=webhook-url="http://n8n:5678/webhook/opac"

# Deployment
kubectl apply -f deployment.yaml

# CronJob
kubectl apply -f cronjob.yaml

# Verificar
kubectl get pods | grep opac
kubectl logs -f deployment/opac-scraper
```

---

## 🔄 Opción 6: Integración con n8n

### Setup n8n en Docker
```bash
# Docker Compose con n8n
cat > docker-compose.yml << 'EOF'
version: '3.8'
services:
  n8n:
    image: n8nio/n8n:latest
    ports:
      - "5678:5678"
    environment:
      - N8N_HOST=localhost
      - N8N_PORT=5678
  
  opac-scraper:
    build: .
    depends_on:
      - n8n
    networks:
      - opac-network

networks:
  opac-network:
EOF

docker-compose up
```

### Workflow en n8n
1. Crear webhook trigger en `/opac-search`
2. Execute HTTP request a `http://opac-scraper/search`
3. Process results con Function node
4. Store en DB o enviar notificación

Ver [ADVANCED_N8N_INTEGRATION.md](ADVANCED_N8N_INTEGRATION.md) para detalles.

---

## 📊 Opción 7: AWS ECS

### Task Definition
```json
{
  "family": "opac-scraper",
  "containerDefinitions": [
    {
      "name": "opac-scraper",
      "image": "your-ecr-registry.dkr.ecr.region.amazonaws.com/opac-univalle-scraper:latest",
      "environment": [
        {
          "name": "SEARCH_QUERY",
          "value": "calculo"
        },
        {
          "name": "MAX_PAGES",
          "value": "3"
        }
      ],
      "mountPoints": [
        {
          "containerPath": "/data",
          "sourceVolume": "opac-data"
        }
      ],
      "memory": 1024,
      "cpu": 512
    }
  ],
  "volumes": [
    {
      "name": "opac-data",
      "efsVolumeConfiguration": {
        "fileSystemId": "fs-xxx",
        "transitEncryption": "ENABLED"
      }
    }
  ]
}
```

### EventBridge Rule para ejecución periódica
```bash
# Crear rule
aws events put-rule \
  --name opac-scraper-trigger \
  --schedule-expression "rate(6 hours)"

# Agregar target
aws events put-targets \
  --rule opac-scraper-trigger \
  --targets "Id"="1","Arn"="arn:aws:ecs:region:account:cluster/default","RoleArn"="arn:aws:iam::account:role/ecsTaskExecutionRole"
```

---

## 📦 Opción 8: GitHub Actions (CI/CD)

### Workflow para testing automático
```yaml
# .github/workflows/test.yml
name: Test OPAC Scraper

on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest
    
    steps:
    - uses: actions/checkout@v3
    
    - name: Setup Node.js
      uses: actions/setup-node@v3
      with:
        node-version: '18'
    
    - name: Install dependencies
      run: npm ci
    
    - name: Install Playwright
      run: npx playwright install --with-deps
    
    - name: Run scraper test
      run: |
        SEARCH_QUERY="test" npm start
        cat ./data/results.json | jq '.status'
    
    - name: Build Docker image
      run: docker build -t opac-univalle-scraper:test .
```

### Workflow para deploy
```yaml
# .github/workflows/deploy.yml
name: Deploy to Registry

on:
  push:
    tags:
      - 'v*'

jobs:
  deploy:
    runs-on: ubuntu-latest
    
    steps:
    - uses: actions/checkout@v3
    
    - name: Login to DockerHub
      uses: docker/login-action@v2
      with:
        username: ${{ secrets.DOCKER_USERNAME }}
        password: ${{ secrets.DOCKER_PASSWORD }}
    
    - name: Build and push
      uses: docker/build-push-action@v4
      with:
        push: true
        tags: |
          username/opac-univalle-scraper:latest
          username/opac-univalle-scraper:${{ github.ref_name }}
```

---

## ✅ Checklist de despliegue

### Antes de desplegar
- [ ] Archivo `.env` configurado correctamente
- [ ] Dockerfile construido sin errores
- [ ] Test local ejecutado exitosamente
- [ ] Logs revisados sin errores
- [ ] Variable `SEARCH_QUERY` definida

### Despliegue
- [ ] Imagen construida
- [ ] Credenciales Docker configuradas (si registry privado)
- [ ] Volúmenes/mounts creados
- [ ] Variables de entorno exportadas
- [ ] Firewall/puertos abiertos

### Post-despliegue
- [ ] Container en estado "running"
- [ ] Logs sin errores
- [ ] Directorio `/data` creado
- [ ] Archivo `results.json` generado
- [ ] JSON válido en salida

### Monitoreo
- [ ] Logs configurados
- [ ] Alertas en caso de falla
- [ ] Backups de datos configurados
- [ ] Métricas siendo capturadas

---

## 📞 Soporte por ambiente

| Ambiente | Soporte | Documentación |
|----------|---------|---------------|
| Local | ✓ | QUICK_START.md |
| Docker Desktop | ✓ | README.md |
| docker-compose | ✓ | docker-compose.yml |
| VPS/EC2 | ✓ | Sección 4 arriba |
| Kubernetes | ✓ | Sección 5 arriba |
| ECS | ✓ | Sección 7 arriba |
| n8n | ✓ | ADVANCED_N8N_INTEGRATION.md |

---

## 🆘 Troubleshooting por ambiente

### Docker: "Permission denied"
```bash
sudo usermod -aG docker $USER
newgrp docker
```

### Kubernetes: CrashLoopBackOff
```bash
kubectl logs <pod-name>
kubectl describe pod <pod-name>
```

### ECS: Task fails silently
```bash
# Ver logs en CloudWatch
aws logs tail /ecs/opac-scraper --follow
```

---

## 🎓 Próximos pasos

1. **Selecciona tu ambiente** de arriba
2. **Sigue los pasos** de instalación
3. **Verifica** con el checklist
4. **Monitorea** en producción
5. **Documenta** cambios locales

**¡Éxito en tu despliegue!** 🚀
