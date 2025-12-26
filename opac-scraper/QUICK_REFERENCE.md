# 🚀 Quick Reference Guide

One-page cheat sheet for the most common tasks.

---

## Start Services

### Start Scraper API
```bash
docker-compose up -d scraper
# or
docker run -d -p 3000:3000 -e SCRAPER_MODE=api opac-univalle-scraper
```

### Start n8n
```bash
docker-compose up -d n8n
# Access: http://localhost:5678
```

### Start Both
```bash
docker-compose up -d
```

### Check Status
```bash
docker-compose ps
# or
docker ps
```

---

## Test Scraper

### Health Check
```bash
curl http://localhost:3000/health
```

### Search Library
```bash
curl -X POST http://localhost:3000/search \
  -H "Content-Type: application/json" \
  -d '{"query":"cálculo"}'
```

### Search with Options
```bash
curl -X POST http://localhost:3000/search \
  -H "Content-Type: application/json" \
  -d '{
    "query":"cálculo",
    "max_pages":2,
    "debug":true
  }'
```

---

## Test n8n Workflow

### Trigger Webhook
```bash
curl -X POST http://localhost:5678/webhook/study-request \
  -H "Content-Type: application/json" \
  -d '{
    "query":"Aprender cálculo",
    "preferences":{
      "max_books":5,
      "weeks":8
    }
  }'
```

### Check Execution
1. Go to http://localhost:5678
2. Click "Executions" in left menu
3. View latest execution
4. Check "Output" tab

---

## Environment Variables

### Scraper (.env)
```bash
TIMEZONE=America/Bogota
HEADLESS=true
MAX_PAGES=3
SEARCH_QUERY=cálculo
DEBUG=false
NODE_ENV=production
PLAYWRIGHT_BROWSERS_PATH=/ms-playwright
SCRAPER_MODE=api
PORT=3000
```

### n8n (.env)
```bash
N8N_HOST=0.0.0.0
N8N_PORT=5678
N8N_PROTOCOL=http
N8N_WEBHOOK_URL=http://localhost:5678/
OPENAI_API_KEY=sk-...
SCRAPER_URL=http://scraper:3000
```

---

## Common Issues

| Issue | Fix |
|-------|-----|
| Port already in use | `lsof -i :3000` (macOS/Linux) or `netstat -ano \| find ":3000"` (Windows) |
| CORS error | Scraper has CORS enabled, check headers |
| Timeout | Increase timeout in n8n node settings |
| OpenAI error | Check API key format and balance |
| No results | Try "cálculo" (test query) |
| Docker won't start | Check logs: `docker-compose logs scraper` |

---

## File Locations

### Workflow Export
```
n8n-study-plan-builder-workflow.json
```

### API Server
```
scraper-api.js (port 3000)
```

### Generated Files
```
./data/results.json (scraper output)
./n8n_data/ (n8n database)
./study-plans/ (saved plans)
```

---

## Key Endpoints

| Endpoint | Method | Purpose |
|----------|--------|---------|
| `/health` | GET | Scraper health |
| `/search` | POST | Search library |
| `/webhook/study-request` | POST | Trigger workflow |
| `:5678` | - | n8n web interface |

---

## Workflow Nodes (Quick Map)

```
1. Webhook (receive)
   ↓
2-3. Set + Respond (202)
   ↓
4-6. AI + Parse + Normalize
   ↓
7-11. Loop Scraper (search books)
   ↓
12-13. AI Plan + Parse
   ↓
14-16. Validate + Status
   ↓
17-18. Save + Reply
```

---

## View Logs

### Scraper Logs
```bash
docker-compose logs scraper -f
# or
docker logs <container_id> -f
```

### n8n Logs
```bash
docker-compose logs n8n -f
```

### All Logs
```bash
docker-compose logs -f
```

---

## Configuration Files

### View Config
```bash
# Docker Compose
cat docker-compose.yml

# Environment
cat .env
cat .env.example

# Workflow
cat n8n-study-plan-builder-workflow.json
```

### Edit Config
```bash
# Environment variables
nano .env
# (or edit in your editor)

# Restart to apply
docker-compose restart
```

---

## Database & Storage

### Scraper Data
```bash
# View results
cat ./data/results.json

# Clear old results
rm ./data/results.json
```

### n8n Database
```bash
# Backup
cp ./n8n_data/database.sqlite ./backup/database.sqlite

# Reset (WARNING: deletes all workflows)
rm ./n8n_data/database.sqlite*
docker-compose restart
```

---

## Performance Tuning

### For Slow Queries
1. Reduce `max_pages` in workflow
2. Set `batch_size=1` in SplitInBatches
3. Increase `timeout` in HTTP Request nodes
4. Check network connectivity

### For Slow AI Responses
1. Use `gpt-3.5-turbo` instead of `gpt-4`
2. Simplify AI prompts
3. Add caching layer

### For High Load
1. Use SplitInBatches with smaller batches
2. Increase timeout values
3. Monitor memory usage: `docker stats`
4. Consider async processing

---

## Backup & Restore

### Backup Everything
```bash
# Create backup directory
mkdir -p ./backups

# Backup database
cp -r ./n8n_data ./backups/n8n_data_$(date +%Y%m%d)

# Backup results
cp -r ./data ./backups/data_$(date +%Y%m%d)

# Backup workflow
cp n8n-study-plan-builder-workflow.json ./backups/workflow_$(date +%Y%m%d).json
```

### Restore Database
```bash
rm -rf ./n8n_data
cp -r ./backups/n8n_data_YYYYMMDD ./n8n_data
docker-compose restart n8n
```

---

## Development Commands

### Build Scraper
```bash
docker build -t opac-univalle-scraper .
```

### Build Alpine
```bash
docker build -f Dockerfile.alpine -t opac-univalle-scraper:alpine .
```

### Run Tests
```bash
node scripts/test_apis.py
# or
npm test
```

### Debug Mode
```bash
docker run -it --env DEBUG=true opac-univalle-scraper
```

---

## Monitoring

### Check Resource Usage
```bash
docker stats

# or for specific container
docker stats scraper
```

### Monitor API
```bash
# Count requests
docker logs scraper | grep "POST /search" | wc -l

# Check response times
docker logs scraper | grep "duration_ms"

# Find errors
docker logs scraper | grep "ERROR"
```

---

## Import Workflow to n8n

### Method 1: Web UI
1. Go to http://localhost:5678
2. Click "Workflows" → "Import"
3. Select `n8n-study-plan-builder-workflow.json`
4. Click "Import"

### Method 2: Copy to Volume
```bash
cp n8n-study-plan-builder-workflow.json ./n8n_data/
```

### Method 3: API
```bash
curl -X POST http://localhost:5678/api/v1/workflows \
  -H "X-N8N-API-KEY: $N8N_API_KEY" \
  -d @n8n-study-plan-builder-workflow.json
```

---

## Get API Key from OpenAI

1. Go to https://platform.openai.com/api/account/api-keys
2. Create new secret key
3. Copy key (shows only once!)
4. Set in n8n:
   - Credentials → Create Credential
   - Select "OpenAI"
   - Paste key
   - Save

---

## Docker Cleanup

### Remove Stopped Containers
```bash
docker-compose down
```

### Remove Images
```bash
docker rmi opac-univalle-scraper
```

### Clean Everything (WARNING!)
```bash
docker system prune -a
# Removes: images, containers, networks
# Keeps: volumes
```

### Preserve Data on Cleanup
```bash
# Backup first
cp -r ./n8n_data ./backup/

# Clean
docker-compose down

# Restore
rm -rf ./n8n_data
cp -r ./backup/n8n_data ./
```

---

## Troubleshooting Checklist

- [ ] Services running? `docker-compose ps`
- [ ] Ports available? `lsof -i :3000 :5678`
- [ ] Logs clear? `docker-compose logs`
- [ ] Config loaded? `docker inspect <container>`
- [ ] Network OK? `docker network ls`
- [ ] Volumes mounted? `docker volume ls`

---

## Documentation Navigation

| Need | Document |
|------|----------|
| 5 min setup | N8N_QUICK_START.md |
| Overview | N8N_README.md |
| Architecture | N8N_STUDY_PLAN_BUILDER.md |
| Production | N8N_CONFIGURATION_GUIDE.md |
| Testing | N8N_TEST_CASES.md |
| Scraper only | README.md |
| This page | QUICK_REFERENCE.md |

---

## Keyboard Shortcuts

### In n8n UI
| Shortcut | Action |
|----------|--------|
| Ctrl+S | Save workflow |
| Ctrl+L | Clear console |
| Ctrl+/ | Comment node |
| Ctrl+A | Select all nodes |
| Del | Delete selected |

### In Terminal
| Shortcut | Action |
|----------|--------|
| Ctrl+C | Stop container |
| Ctrl+D | Exit container |
| ↑ | Previous command |
| ↓ | Next command |

---

## One-Liners

```bash
# Start everything
docker-compose up -d && echo "Services started!"

# Check all ports
netstat -an | grep LISTEN

# See last 20 log lines
docker-compose logs --tail=20

# Follow logs for scraper only
docker-compose logs -f scraper

# Stop everything
docker-compose down

# Restart specific service
docker-compose restart scraper

# Update image
docker-compose pull && docker-compose up -d

# Save container state
docker commit <container_id> mybackup:latest

# Inspect scraper logs for errors
docker logs scraper 2>&1 | grep -i error
```

---

## Performance Baseline

| Operation | Time | Notes |
|-----------|------|-------|
| Health check | <50ms | Quick ping |
| Search 1 book | 3-8s | One page scrape |
| Search 5 books | 20-50s | Per-book sequential |
| AI recommendation | 5-10s | GPT-4 call |
| AI study plan | 10-20s | GPT-4 call |
| Total workflow | 40-100s | For 5 books |

---

## Emergency Commands

```bash
# Kill stuck process
killall node
killall docker

# Reset everything (DANGEROUS!)
docker-compose down -v
rm -rf ./n8n_data ./data

# Free disk space
docker system prune -a --volumes

# Emergency stop
docker-compose kill

# View running processes in container
docker exec <container> ps aux
```

---

## Remember

✅ Always backup before making changes  
✅ Test in development first  
✅ Monitor logs during first run  
✅ Document your custom changes  
✅ Keep credentials safe  
✅ Update dependencies regularly  

❌ Don't ignore error logs  
❌ Don't hardcode secrets  
❌ Don't skip backups  
❌ Don't over-scrape (rate limits!)  
❌ Don't forget to restart after config changes  

---

**Last Updated:** 2025-12-24  
**Version:** 1.0  
**Status:** ✅ Complete
