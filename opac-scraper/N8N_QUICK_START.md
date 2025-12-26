# Study Plan Builder - Quick Integration Guide

## 30-Minute Setup

### Step 1: Import Workflow (5 min)

```bash
# 1. Open n8n UI
open http://localhost:5678

# 2. Menu: Workflows → Create New → Import from JSON
# 3. Paste contents of: n8n-study-plan-builder-workflow.json
# 4. Click Import & Activate
```

### Step 2: Configure OpenAI (5 min)

```bash
# In n8n UI:
# 1. Credentials (icon in top-right) → + New
# 2. Select: OpenAI
# 3. Paste API Key from: https://platform.openai.com/api-keys
# 4. Name: openai_api
# 5. Save
```

### Step 3: Set Environment Variables (5 min)

**For Docker:**
```bash
export SCRAPER_URL=http://scraper:3000/search
export OPENAI_MODEL=gpt-4
export TZ=America/Bogota
```

**For Docker Compose:**
```yaml
environment:
  SCRAPER_URL: http://scraper:3000/search
  OPENAI_MODEL: gpt-4
  TZ: America/Bogota
```

### Step 4: Start Scraper (5 min)

```bash
# Option A: Docker Run
docker run -d \
  -p 3000:3000 \
  -e SCRAPER_MODE=api \
  opac-univalle-scraper

# Option B: Docker Compose
docker-compose up scraper -d
```

### Step 5: Test (5 min)

```bash
curl -X POST http://localhost:5678/webhook/study-request \
  -H "Content-Type: application/json" \
  -d '{
    "user_id":"test@test.com",
    "query":"cálculo",
    "preferences":{"max_books":3}
  }'
```

Expected response:
```json
{
  "status": "processing",
  "job_id": "abc123..."
}
```

✅ **Done!** Workflow is ready.

---

## Full Integration Checklist

- [ ] n8n installed and running on port 5678
- [ ] Workflow imported and activated
- [ ] OpenAI credential configured
- [ ] SCRAPER_URL environment variable set
- [ ] Scraper API running on port 3000 or configured endpoint
- [ ] Test webhook returns 202 + job_id
- [ ] Check n8n execution history shows successful run
- [ ] Files created in storage (`study-plan-*.json`)

---

## API Endpoints

### Workflow Trigger

```
POST /webhook/study-request
```

**Body:**
```json
{
  "user_id": "string",
  "query": "string (study goal)",
  "preferences": {
    "language": "es|en",
    "max_books": 1-20,
    "max_pages": 1-10
  },
  "reply_webhook": "string (optional)"
}
```

**Response:**
```json
{
  "status": "processing",
  "job_id": "string"
}
```

### Check Execution Status (n8n API)

```
GET /api/v1/executions/{job_id}
Authorization: Bearer {N8N_API_KEY}
```

---

## Minimal Example (Copy-Paste)

### 1. Start All Services

```bash
# Terminal 1: Start scraper
docker run -d -p 3000:3000 \
  -e SCRAPER_MODE=api \
  opac-univalle-scraper

# Terminal 2: Start n8n (if not running)
docker run -d -p 5678:5678 \
  -e OPENAI_API_KEY=sk-YOUR_KEY \
  -e SCRAPER_URL=http://scraper:3000/search \
  n8n

# Terminal 3: Import workflow
curl -X POST http://localhost:5678/api/v1/workflows \
  -H "Content-Type: application/json" \
  -d @n8n-study-plan-builder-workflow.json
```

### 2. Send Request

```bash
curl -X POST http://localhost:5678/webhook/study-request \
  -H "Content-Type: application/json" \
  -d '{
    "user_id":"test@example.com",
    "query":"cálculo multivariable",
    "preferences":{"max_books":5,"max_pages":2}
  }'
```

### 3. Wait 1-2 Minutes

The workflow will:
1. Generate book recommendations ✓
2. Search library for each book ✓
3. Create personalized study plan ✓
4. Save to file ✓

### 4. Check Results

```bash
# In n8n: Executions → Click latest → View output
# Or check disk: study-plan-<job_id>.json
```

---

## Docker Compose One-Liner

```yaml
# docker-compose.yml
version: '3.8'
services:
  scraper:
    image: opac-univalle-scraper:latest
    container_name: opac-scraper
    environment:
      SCRAPER_MODE: api
      API_PORT: 3000
    ports:
      - "3000:3000"
    volumes:
      - scraper-data:/data

  n8n:
    image: n8n
    container_name: n8n-study
    environment:
      OPENAI_API_KEY: ${OPENAI_API_KEY}
      SCRAPER_URL: http://scraper:3000/search
    ports:
      - "5678:5678"
    volumes:
      - n8n-data:/home/node/.n8n
    depends_on:
      - scraper

volumes:
  scraper-data:
  n8n-data:
```

Run:
```bash
OPENAI_API_KEY=sk-... docker-compose up -d
```

Then import workflow and you're done!

---

## Quick Reference

| Task | Command |
|------|---------|
| Start all | `docker-compose up -d` |
| Check scraper | `curl http://localhost:3000/health` |
| View logs | `docker logs opac-scraper` |
| Test workflow | `curl -X POST http://localhost:5678/webhook/study-request ...` |
| Import workflow | In n8n UI → Workflows → Create → Import |
| Add API key | In n8n UI → Credentials → + New → OpenAI |

---

## Next Steps

1. **Production Setup:** See [N8N_CONFIGURATION_GUIDE.md](N8N_CONFIGURATION_GUIDE.md)
2. **Advanced Features:** See [N8N_STUDY_PLAN_BUILDER.md](N8N_STUDY_PLAN_BUILDER.md)
3. **Testing:** See [N8N_TEST_CASES.md](N8N_TEST_CASES.md)
4. **Troubleshooting:** Check documentation or logs

---

## Support

- **Issue?** Check execution logs in n8n UI
- **Scraper error?** Check `/data/scrape.log` in container
- **API key?** Verify on OpenAI dashboard
- **Network?** Ensure containers can communicate

---

**Ready to build study plans!** 🚀
