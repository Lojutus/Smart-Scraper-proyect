# Study Plan Builder - Configuration & Examples

## Quick Start

### 1. Minimal Setup (5 minutes)

```bash
# 1. Import workflow into n8n
# File: n8n-study-plan-builder-workflow.json

# 2. Add OpenAI Credential
# n8n UI → Credentials → + New → OpenAI
# Paste your API key

# 3. Set environment variable
export SCRAPER_URL=http://localhost:3000/search

# 4. Test
curl -X POST http://localhost:5678/webhook/study-request \
  -H "Content-Type: application/json" \
  -d '{"query":"cálculo", "preferences":{"max_books":3}}'
```

---

## Environment Configuration

### .env File (for n8n container)

```bash
# OpenAI Configuration
OPENAI_API_KEY=sk-...your-key...
OPENAI_MODEL=gpt-4
OPENAI_TEMPERATURE=0.7
OPENAI_MAX_TOKENS=2000

# Scraper Service
SCRAPER_URL=http://scraper:3000/search
SCRAPER_TIMEOUT=60000
SCRAPER_RETRIES=3

# n8n Configuration
N8N_PORT=5678
N8N_HOST=0.0.0.0
N8N_PROTOCOL=http
N8N_WEBHOOK_URL=http://localhost:5678

# Timezone
TZ=America/Bogota

# Optional: Database for tracking
DATABASE_URL=postgresql://...
```

### Docker Compose Example

```yaml
version: '3.8'

services:
  # OPAC Scraper API
  scraper:
    image: opac-univalle-scraper:latest
    container_name: opac-scraper
    environment:
      HEADLESS: 'true'
      TIMEZONE: America/Bogota
      SCRAPER_MODE: api  # or 'cli' for fallback
      API_PORT: 3000
    ports:
      - "3000:3000"
    volumes:
      - scraper-data:/data
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost:3000/health"]
      interval: 10s
      timeout: 5s
      retries: 3

  # n8n Workflow Engine
  n8n:
    image: n8n
    container_name: n8n-study-plan
    environment:
      N8N_PORT: 5678
      N8N_HOST: 0.0.0.0
      OPENAI_API_KEY: ${OPENAI_API_KEY}
      SCRAPER_URL: http://scraper:3000/search
      TZ: America/Bogota
    ports:
      - "5678:5678"
    volumes:
      - n8n-data:/home/node/.n8n
      - ./workflows:/workflows
    depends_on:
      scraper:
        condition: service_healthy
    networks:
      - opac-network

volumes:
  scraper-data:
  n8n-data:

networks:
  opac-network:
    driver: bridge
```

Run with:
```bash
docker-compose up -d
```

---

## API Request Examples

### 1. Basic Request (ES - Spanish)

```bash
curl -X POST http://localhost:5678/webhook/study-request \
  -H "Content-Type: application/json" \
  -d '{
    "user_id": "user123",
    "query": "Necesito estudiar ecuaciones diferenciales para mi carrera de ingeniería",
    "preferences": {
      "language": "es",
      "max_books": 8,
      "max_pages": 3
    }
  }'
```

**Response:**
```json
{
  "status": "processing",
  "job_id": "12345abcde"
}
```

### 2. With Reply Webhook

```bash
curl -X POST http://localhost:5678/webhook/study-request \
  -H "Content-Type: application/json" \
  -d '{
    "user_id": "prof@university.edu",
    "query": "Plan de estudio avanzado en análisis real para estudiantes de maestría",
    "preferences": {
      "language": "es",
      "max_books": 12,
      "max_pages": 5
    },
    "reply_webhook": "https://webhook.site/abc123xyz"
  }'
```

Your webhook will receive a POST 5-10 minutes later with the complete plan.

### 3. Advanced Request (EN - English)

```bash
curl -X POST http://localhost:5678/webhook/study-request \
  -H "Content-Type: application/json" \
  -d '{
    "user_id": "john.doe@company.com",
    "query": "Learn multivariate calculus with applications to machine learning",
    "preferences": {
      "language": "en",
      "max_books": 10,
      "max_pages": 4
    }
  }' -v
```

### 4. Using Python Requests

```python
import requests
import json

url = "http://localhost:5678/webhook/study-request"
payload = {
    "user_id": "user@example.com",
    "query": "Estudio de cálculo vectorial y sus aplicaciones",
    "preferences": {
        "language": "es",
        "max_books": 6,
        "max_pages": 2
    },
    "reply_webhook": "https://my-server.com/handle-plan"
}

response = requests.post(url, json=payload)
print(response.json())
# Output: {"status": "processing", "job_id": "..."}

# To check status, query n8n API:
# GET http://localhost:5678/api/v1/workflows/executions/<job_id>
```

---

## Expected Output Format

### Study Plan JSON Structure

```json
{
  "job_id": "workflow_exec_12345",
  "timestamp": "2025-12-24T16:30:00.000Z",
  "original_query": "Quiero estudiar cálculo multivariable",
  "status": "success",
  "plan": {
    "plan_title": "Fundamentos de Cálculo Multivariable - Plan Personalizado",
    "duration_weeks": 10,
    "compatibility_score": 0.94,
    "selected_books": [
      {
        "title": "Cálculo multivariable (v2)",
        "authors": "Anton, Howard; Bivens, Irl; Davis, Stephen",
        "isbn": "9786070501197",
        "year": "2009",
        "copies": 1,
        "rationale": "Cobertura completa de cálculo multivariable con énfasis en aplicaciones"
      },
      {
        "title": "Cálculo : trascendentes tempranas",
        "authors": "Anton, Howard",
        "isbn": "9786070500794",
        "year": "2009",
        "copies": 2,
        "rationale": "Fundamentos sólidos para transiciones suaves a multivariable"
      }
    ],
    "weekly": [
      {
        "week": 1,
        "goals": [
          "Comprender espacios euclidianos multidimensionales",
          "Dominar la notación de vectores y normas",
          "Introducirse a funciones multivariables"
        ],
        "readings": [
          {
            "book_title": "Cálculo multivariable (v2)",
            "chapters": "1, 2",
            "hours": 6,
            "notes": "Enfatizar en R^n, espacios vectoriales y topología básica"
          },
          {
            "book_title": "Cálculo : trascendentes tempranas",
            "chapters": "12.1-12.3",
            "hours": 2,
            "notes": "Repaso de vectores en el plano y espacio"
          }
        ],
        "total_hours": 8,
        "assessment": "Ejercicios propuestos del capítulo 1 + quiz autoevaluación"
      },
      {
        "week": 2,
        "goals": [
          "Calcular y entender derivadas parciales",
          "Aplicar regla de la cadena multivariable",
          "Resolver problemas de tasas de cambio"
        ],
        "readings": [
          {
            "book_title": "Cálculo multivariable (v2)",
            "chapters": "3, 4",
            "hours": 7,
            "notes": "Derivadas parciales, diferenciales, matriz Jacobiana"
          }
        ],
        "total_hours": 7,
        "assessment": "Ejercicios 3.1-3.8, problemas de aplicación"
      }
    ],
    "summary": "Este plan de 10 semanas progresa sistemáticamente desde espacios euclidianos hasta funciones vectoriales. Se enfatiza la intuición geométrica y las aplicaciones prácticas en ingeniería. Se incluyen ejercicios progresivos y evaluaciones formativas cada dos semanas."
  },
  "compatibility_score": 0.94,
  "all_results": [
    {
      "title": "Cálculo multivariable (v2)",
      "authors": "Anton, Howard; Bivens, Irl; Davis, Stephen",
      "isbn": "9786070501197",
      "year": "2009",
      "copies": 1,
      "type": "Libros",
      "source_recommendation": "Cálculo multivariable (v2)",
      "found": true
    }
  ]
}
```

---

## Node Configuration Details

### AI - generate_book_list Node

**Model:** GPT-4 (recommended) or GPT-3.5-turbo (faster/cheaper)

**Temperature:** 0.7 (balanced creativity/consistency)

**Max Tokens:** 2000 (enough for 10-15 books)

**Prompt Engineering Tips:**

- Add context: "You are a university librarian..."
- Be specific about output format: "Output MUST be strict JSON array"
- Include examples in prompt
- Avoid ambiguous terms

### AI - create_study_plan Node

**Model:** GPT-4 (required for complex reasoning)

**Temperature:** 0.5 (more deterministic for structured plans)

**Max Tokens:** 4000 (for detailed weekly breakdowns)

**Prompt Tips:**

- Provide both AI recommendations AND library results
- Specify exact JSON schema expected
- Ask for compatibility score reasoning
- Request week-by-week breakdown

### HTTP Request - call_scraper_api Node

**Timeout:** 60 seconds (adjust if scraper is slow)

**Retry Strategy:**
```
Initial: 1s wait
Retry 1: 2s wait
Retry 2: 4s wait
Retry 3: 8s wait
```

**Headers to Add (optional):**
```json
{
  "Authorization": "Bearer {{$env.SCRAPER_API_KEY}}",
  "X-Request-ID": "{{$execution.id}}"
}
```

---

## Monitoring & Debugging

### View Execution Details

```bash
# Get execution by ID
curl http://localhost:5678/api/v1/executions/12345 \
  -H "Authorization: Bearer YOUR_N8N_API_KEY"

# List recent executions
curl http://localhost:5678/api/v1/executions \
  -H "Authorization: Bearer YOUR_N8N_API_KEY"
```

### Check Scraper Logs

```bash
# If running in Docker
docker logs opac-scraper

# Or check saved logs
cat /data/scrape.log | tail -50
```

### Enable Verbose Logging in n8n

Add to `.env`:
```bash
NODE_ENV=debug
N8N_LOG_LEVEL=debug
```

### Monitor Resource Usage

```bash
# CPU and memory usage of containers
docker stats opac-scraper n8n-study-plan

# Scraper API health check
curl http://localhost:3000/health -v
```

---

## Common Issues & Solutions

### Issue: "SCRAPER_URL connection refused"

**Cause:** Scraper service not running or wrong address  
**Solution:**
```bash
# Check if scraper is running
docker ps | grep opac-scraper

# If not running, start it
docker run -d -p 3000:3000 opac-univalle-scraper

# If using Docker Compose
docker-compose up scraper -d
```

### Issue: "OpenAI API key invalid"

**Cause:** Key not set or incorrect  
**Solution:**
```bash
# Verify key is set
echo $OPENAI_API_KEY

# Update in n8n Credentials UI
# Settings → Credentials → openai_api → Edit

# Test key directly
curl https://api.openai.com/v1/models \
  -H "Authorization: Bearer sk-YOUR_KEY"
```

### Issue: "AI response is not valid JSON"

**Cause:** Model returned markdown or other format  
**Solution:**
1. Edit AI node prompt: ensure it ends with "respond with ONLY JSON"
2. Lower temperature from 0.7 to 0.5
3. Increase max_tokens
4. Try simpler example in prompt

### Issue: "Workflow timeout"

**Cause:** Scraper is slow or no results  
**Solution:**
1. Increase timeout in `HTTP Request - call_scraper_api` to 120s
2. Reduce `max_pages` preference to 1-2
3. Check scraper logs for bottlenecks
4. Use CLI mode if API is overloaded

### Issue: "No books found"

**Cause:** Query doesn't match library catalog  
**Solution:**
1. Test query in OPAC directly: https://opac.univalle.edu.co
2. Ask AI for alternative search terms
3. Check if books exist in other languages
4. Try broader queries (e.g., "cálculo" instead of "cálculo multivariable tensor")

---

## Performance Benchmarks

| Metric | Expected | Notes |
|--------|----------|-------|
| Time to First Response | < 1 second | Webhook responds immediately |
| AI Book Generation | 5-15 seconds | Depends on OpenAI API load |
| Per-Book Scraper | 3-8 seconds | Network + parsing |
| 5 Books Total | 20-50 seconds | Sequential with retries |
| AI Plan Generation | 10-20 seconds | Complex reasoning |
| Total Workflow | 40-100 seconds | End-to-end |

**Memory Usage:**
- n8n container: ~300-500 MB
- Scraper container: ~800 MB
- Combined: ~1.5 GB

---

## Advanced Customizations

### Add Slack Notification on Review Needed

After node `If - needs_review` → True branch:

1. Add **Slack** node
2. Configure:
   - **Channel:** #library-reviews
   - **Message:**
     ```
     Study plan needs review!
     Job ID: {{$execution.id}}
     Compatibility: {{$node["If - needs_review"].json.compatibility_score}}
     Query: {{$node["Set - normalize_recommendations"].json.query}}
     ```

### Add Database Persistence

After node `Write Binary File`:

1. Add **PostgreSQL** or **MySQL** node
2. Insert:
   ```sql
   INSERT INTO study_plans (job_id, user_id, query, plan_json, compatibility_score, created_at)
   VALUES ($1, $2, $3, $4, $5, NOW());
   ```
3. Parameters:
   - `$1`: {{$execution.id}}
   - `$2`: {{$json.user_id}}
   - `$3`: {{$json.query}}
   - `$4`: {{JSON.stringify($json.plan)}}
   - `$5`: {{$json.compatibility_score}}

### Add PDF Export

After node `Write Binary File`:

1. Add **HTTP Request** to external PDF service (e.g., WeasyPrint)
2. Send plan JSON as input
3. Receive PDF file
4. Email to user or save to S3

### Support Multiple Languages

Edit prompts to include:
```
User language preference: {{preferences.language}}
Respond in {{preferences.language === 'es' ? 'Spanish' : 'English'}}
```

### Rate Limiting Per User

Add before node `AI - generate_book_list`:

1. **Function** node:
   ```javascript
   const redis = require('redis');
   const client = redis.createClient();
   const key = `user:${$json.user_id}:daily`;
   
   const count = await client.incr(key);
   if (count === 1) await client.expire(key, 86400);
   
   if (count > 10) {
     throw new Error('Daily limit exceeded');
   }
   
   return { rate_limit_remaining: 10 - count };
   ```

---

## Support & Maintenance

### Regular Updates

1. Monitor OpenAI API changes (pricing, models, rate limits)
2. Update scraper when OPAC interface changes
3. Review and refine prompts quarterly based on feedback
4. Update workflow documentation when nodes change

### Backup & Recovery

```bash
# Export workflow
curl http://localhost:5678/api/v1/workflows/<workflow_id>/export \
  -H "Authorization: Bearer YOUR_TOKEN" > workflow.json

# Backup database
docker exec n8n-db pg_dump -U n8n > n8n_backup.sql
```

### A/B Testing Prompts

Create two workflow versions with different AI prompts. Track metrics:
- Compatibility score
- Books found ratio
- User satisfaction
- Plan diversity

---

**Document Version:** 1.0  
**Last Updated:** 2025-12-24  
**Maintained By:** Study Plan Builder Project
