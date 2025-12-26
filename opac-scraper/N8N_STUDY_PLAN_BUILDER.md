# n8n Study Plan Builder Workflow

Complete automation workflow for generating personalized study plans using AI and library resources.

## Overview

The **Study Plan Builder** is an n8n workflow that:

1. Receives a user study request via webhook
2. Generates book recommendations using OpenAI/GPT
3. Searches the library (OPAC Univalle) for each recommended book
4. Normalizes and aggregates results
5. Creates a structured study plan with weekly modules using AI
6. Returns the plan via webhook or saves to file

## Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                     STUDY PLAN BUILDER FLOW                      │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  Webhook Input  →  Parse Request  →  AI (Generate Books)       │
│         ↓                                      ↓                 │
│    Job Created                        Normalize Recommendations │
│         ↓                                      ↓                 │
│   Respond 202              [Book 1, Book 2, ..., Book N]        │
│         ↓                                      ↓                 │
│   Background               SplitInBatches (per_book)            │
│   Processing               │                   │                 │
│                 ┌──────────┴─────────────┬─────┴─────┐          │
│                 ↓                        ↓           ↓           │
│            Scraper API            Scraper API    ...           │
│            (Book 1 search)        (Book 2)                     │
│                 ↓                        ↓           ↓           │
│            Normalize Results   ← ─ ─ ─ ─ ─ ─ ─ ─ ─ ┘           │
│                 ↓                                    │           │
│            Accumulate in Context ← ───────────────┘             │
│                 ↓                                                │
│       Set: collected_results                                   │
│                 ↓                                                │
│       AI (Create Study Plan)                                   │
│       ├─ Original query                                         │
│       ├─ Recommendations                                        │
│       └─ Library results                                        │
│                 ↓                                                │
│       Parse & Validate Plan                                    │
│                 ↓                                                │
│         If Compatibility < 0.4                                 │
│         or No Results → needs_review                           │
│                 ↓                                                │
│       Write Binary File (JSON)                                 │
│       └─ Save to disk with job_id                              │
│                 ↓                                                │
│       HTTP Reply Webhook (if provided)                         │
│       └─ POST plan + metadata to client                        │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

## Nodes Explained

### 1. Webhook - receive_request
- **Type:** Webhook Trigger
- **Path:** `/study-request`
- **Method:** POST
- **Purpose:** Entry point for study requests
- **Expected Payload:**
  ```json
  {
    "user_id": "user@example.com",
    "query": "Quiero estudiar cálculo multivariable para ingeniería",
    "preferences": {
      "language": "es",
      "max_books": 10,
      "max_pages": 3
    },
    "reply_webhook": "https://example.com/receive-plan"
  }
  ```

### 2. Set - initial_context
- **Type:** Set Node
- **Purpose:** Initialize job metadata
- **Outputs:**
  - `job_id` (execution ID)
  - `timestamp_start`
  - `status: "processing"`

### 3. Respond to Webhook
- **Type:** Respond to Webhook
- **Purpose:** Immediate 200 OK response with `job_id` (async processing)
- **Response:**
  ```json
  {
    "status": "processing",
    "job_id": "<execution_id>"
  }
  ```

### 4. AI - generate_book_list
- **Type:** OpenAI Chat
- **Model:** GPT-4 (configurable)
- **Input:** User query + preferences
- **Output:** JSON array of book recommendations
- **Prompt:** Instructs AI to generate structured book list with title, author, reason, year

### 5. Function - parse_recommendations
- **Type:** Function (JavaScript)
- **Purpose:** Parse AI response, handle markdown code blocks, validate JSON
- **Output:** `{recommendations, count, status}`

### 6. Set - normalize_recommendations
- **Type:** Set Node
- **Purpose:** Standardize input data for loop
- **Stores:**
  - `recommendations` (array)
  - `query` (original search)
  - `preferences`
  - `reply_webhook` (if provided)

### 7. SplitInBatches - per_book
- **Type:** Split In Batches
- **Batch Size:** 1 (process one book at a time)
- **Purpose:** Iterate through recommendations to avoid rate limits
- **Loops:** For each book in recommendations array

### 8. HTTP Request - call_scraper_api
- **Type:** HTTP Request
- **Method:** POST
- **URL:** `${SCRAPER_URL}` or default `http://localhost:3000/search`
- **Body:**
  ```json
  {
    "query": "Book Title",
    "max_pages": 3,
    "debug": false
  }
  ```
- **Timeout:** 60 seconds
- **Retries:** 3 (exponential backoff)
- **Expected Response:**
  ```json
  {
    "query": "...",
    "pages_scraped": 1,
    "total_results": 10,
    "results": [
      {
        "title": "...",
        "authors": "...",
        "isbn": "...",
        "year": "...",
        "copies": 5
      }
    ]
  }
  ```

### 9. Function - normalize_scraper_results
- **Type:** Function (JavaScript)
- **Purpose:** Standardize scraper output fields
- **Outputs:** Normalized array with `source_recommendation` field

### 10. Function - accumulate_results
- **Type:** Function (JavaScript)
- **Purpose:** Accumulate results across loop iterations using workflow context
- **Stores in:** `$workflowContext.get('all_results')`

### 11. Set - collected_results
- **Type:** Set Node
- **Purpose:** Move accumulated results from context to node data after loop
- **Outputs:** `all_results` (complete array of library search results)

### 12. AI - create_study_plan
- **Type:** OpenAI Chat
- **Model:** GPT-4 (configurable)
- **Input:** Original query + recommendations + library results
- **Output:** Structured study plan with weekly modules
- **Prompt:** Instructs AI to:
  - Filter and rank books by relevance
  - Create weekly study schedule
  - Estimate hours per week
  - Calculate compatibility score (0-1)

### 13. Function - parse_study_plan
- **Type:** Function (JavaScript)
- **Purpose:** Parse AI study plan, handle markdown blocks, validate JSON
- **Output:** `{plan, compatibility_score, status}`

### 14. If - needs_review
- **Type:** If/Else
- **Condition:** 
  - `compatibility_score < 0.4` OR
  - `no results found (all_results.length === 0)`
- **Branches:**
  - True → Set review status (manual intervention needed)
  - False → Set success status (plan ready)

### 15. Set - review_status / Set - success_status
- **Type:** Set Node
- **Purpose:** Flag workflow status for review or success
- **Outputs:** status, plan, compatibility_score, timestamp_end

### 16. Write Binary File
- **Type:** Write Binary File
- **Path:** `/tmp` or configured storage
- **Filename:** `study-plan-{{job_id}}.json`
- **Contents:**
  ```json
  {
    "job_id": "...",
    "timestamp": "...",
    "original_query": "...",
    "status": "success|needs_review",
    "plan": {...},
    "compatibility_score": 0.85,
    "all_results": [...]
  }
  ```

### 17. HTTP Request - reply_webhook
- **Type:** HTTP Request
- **Method:** POST
- **URL:** `reply_webhook` from input
- **Body:** Complete plan with metadata
- **Purpose:** Return results to client (if webhook was provided)

## Environment Variables & Configuration

### Required n8n Credentials

1. **OpenAI API Key**
   - In n8n: Create credential `openai_api`
   - Set: OpenAI API Key
   - Used by: `AI - generate_book_list` and `AI - create_study_plan` nodes

### Required Environment Variables

```bash
# Scraper service URL (where the scraper API is hosted)
SCRAPER_URL=http://localhost:3000/search
# OR for Docker service:
SCRAPER_URL=http://scraper:3000/search

# Scraper CLI fallback (if API not available)
SCRAPER_CLI=false

# OpenAI model (optional, defaults to gpt-4)
OPENAI_MODEL=gpt-4

# Timeouts (seconds)
SCRAPER_TIMEOUT=60
WEBHOOK_TIMEOUT=30

# Rate limiting
BATCH_SIZE=1
RATE_LIMIT_MS=500

# Timezone
TZ=America/Bogota
```

### n8n Workflow Settings

- **Timezone:** America/Bogota
- **Save Execution Progress:** Enabled
- **Max Executions Per Minute:** Configure as needed (prevent abuse)

## Setup Instructions

### 1. Install the Workflow

1. Open n8n
2. Click **Workflows** → **Create New**
3. Click **Import from URL** or **Paste workflow JSON**
4. Paste contents of `n8n-study-plan-builder-workflow.json`
5. Click **Import**

### 2. Configure OpenAI Credentials

1. In n8n: **Credentials** → **+ New**
2. Select **OpenAI**
3. Paste your OpenAI API Key
4. Save as `openai_api`
5. In the workflow, update nodes `AI - generate_book_list` and `AI - create_study_plan` to use this credential

### 3. Configure Environment Variables

Set in your n8n `.env` file or through n8n Settings:

```bash
SCRAPER_URL=http://scraper-service:3000/search
OPENAI_MODEL=gpt-4
TZ=America/Bogota
```

### 4. Set Up Scraper Service

**Option A: HTTP API (Recommended)**

The scraper must expose a REST API:

```bash
docker run -d \
  -p 3000:3000 \
  -e SCRAPER_MODE=api \
  -v /data:/data \
  opac-univalle-scraper
```

The API must accept:
```bash
POST http://scraper:3000/search
Content-Type: application/json

{
  "query": "calculo",
  "max_pages": 3,
  "debug": false
}
```

And return:
```json
{
  "query": "calculo",
  "pages_scraped": 1,
  "total_results": 10,
  "status": "success",
  "results": [...]
}
```

**Option B: CLI Fallback**

If HTTP API is not available, update node `HTTP Request - call_scraper_api` to use `Execute Command`:

```bash
docker run --rm \
  -e SEARCH_QUERY="{{ $json.title }}" \
  -v /tmp/opac-data:/data \
  opac-univalle-scraper

# Then read /tmp/opac-data/results.json
```

### 5. Test the Workflow

1. In n8n, click the **Execute** button
2. Or use curl (see below)

## Testing

### Test with Curl

```bash
# Basic request
curl -X POST http://localhost:5678/webhook/study-request \
  -H "Content-Type: application/json" \
  -d '{
    "user_id": "test@example.com",
    "query": "Quiero aprender cálculo multivariable",
    "preferences": {
      "language": "es",
      "max_books": 5,
      "max_pages": 2
    }
  }'

# Response (202 Accepted):
{
  "status": "processing",
  "job_id": "12345abcde"
}
```

### Test with Optional Reply Webhook

```bash
curl -X POST http://localhost:5678/webhook/study-request \
  -H "Content-Type: application/json" \
  -d '{
    "user_id": "test@example.com",
    "query": "Quiero aprender cálculo multivariable",
    "preferences": {
      "language": "es",
      "max_books": 5,
      "max_pages": 2
    },
    "reply_webhook": "https://webhook.site/unique-id"
  }'
```

The workflow will POST the completed plan to `reply_webhook` when done.

### Test Directly in n8n

1. Open workflow in edit mode
2. Click **Test Workflow** button
3. Provide test data in the webhook trigger
4. Monitor execution in **Execution History**

## Output Format

### Immediate Response (202 Accepted)

```json
{
  "status": "processing",
  "job_id": "12345abcde"
}
```

### Final Plan JSON (saved to disk & sent to webhook)

```json
{
  "job_id": "12345abcde",
  "timestamp": "2025-12-24T15:00:00.000Z",
  "original_query": "Quiero aprender cálculo multivariable",
  "status": "success",
  "plan": {
    "plan_title": "Fundamentos de Cálculo Multivariable",
    "duration_weeks": 8,
    "compatibility_score": 0.92,
    "selected_books": [
      {
        "title": "Cálculo multivariable (v2)",
        "authors": "Anton, Howard",
        "isbn": "9786070501197",
        "year": "2009",
        "copies": 1,
        "rationale": "Cobertura completa de multivariable con ejercicios progresivos"
      }
    ],
    "weekly": [
      {
        "week": 1,
        "goals": [
          "Comprender funciones multivariables",
          "Dominar derivadas parciales"
        ],
        "readings": [
          {
            "book_title": "Cálculo multivariable (v2)",
            "chapters": "1-3",
            "hours": 5,
            "notes": "Enfatizar en conceptos de funciones de varias variables"
          }
        ],
        "total_hours": 5,
        "assessment": "Ejercicios 1.1-1.5"
      }
    ],
    "summary": "Plan de 8 semanas diseñado para dominar progresivamente cálculo multivariable..."
  },
  "compatibility_score": 0.92,
  "all_results": [
    {
      "title": "Cálculo multivariable (v2)",
      "authors": "Anton, Howard",
      "isbn": "9786070501197",
      "year": "2009",
      "copies": 1,
      "source_recommendation": "Cálculo multivariable (v2)"
    }
  ]
}
```

## Error Handling & Fallbacks

### Low Compatibility Score (< 0.4)

- **Action:** Flag as `needs_review`
- **Notification:** Can be extended to send Slack/email alert
- **Fallback:** Human review required; suggest alternative books

### No Library Results Found

- **Action:** Flag as `needs_review`
- **Status:** `"no_library_results"`
- **Fallback:** AI generates alternative suggestions or recommends external resources

### Scraper Service Timeout

- **Retry:** 3 times with exponential backoff
- **Timeout:** 60 seconds per request
- **Fallback:** Skip book, continue with next (mark with `found: false`)

### Invalid AI Response

- **Action:** Function logs error, sets status to `"error"`
- **Fallback:** Return raw response and mark as `needs_review`

## Monitoring & Logs

### n8n Execution History

- Each execution is logged with full details
- View in n8n UI: **Workflow** → **Executions**
- Includes timing, errors, and output data

### File-Based Logging

Plans are saved to:
```
/tmp/study-plan-<job_id>.json
```

Or configure via `Write Binary File` node settings.

### Metrics to Track

- Execution time (total, per step)
- Compatibility score distribution
- Books found vs. recommended ratio
- Error rates and retry frequency

## Advanced Configuration

### Rate Limiting (Avoid Blocking)

Adjust in `SplitInBatches - per_book`:
- Default batch size: 1
- Can increase to 2-5 if scraper supports parallel
- Add delays between requests: Set node after loop

### Custom Prompts

Edit `AI - generate_book_list` and `AI - create_study_plan` node prompts to:
- Adjust recommendation criteria
- Change plan format
- Add institution-specific requirements

### Support Multiple AI Models

Replace OpenAI nodes with:
- **Anthropic Claude:** HTTP Request to claude API
- **Local LLM:** HTTP Request to local endpoint
- **Google Gemini:** Use official n8n node

### Database Integration

Add a node after `Write Binary File` to:
- Save plan metadata to database
- Track user learning progress
- Archive completed plans

## Troubleshooting

### Webhook Returns 404

**Issue:** Path not found  
**Fix:** Check node `Webhook - receive_request` path is `/study-request` (no leading slash in test)

### OpenAI Returns Invalid JSON

**Issue:** AI response not parsed  
**Fix:** Check prompt ends with "respond with ONLY JSON"  
**Workaround:** Adjust prompt to use stricter formatting

### Scraper Service Connection Refused

**Issue:** Cannot reach scraper  
**Fix:**
1. Verify scraper is running: `docker ps | grep opac`
2. Check `SCRAPER_URL` env var is correct
3. Test: `curl -X POST http://scraper:3000/search -H "Content-Type: application/json" -d '{"query":"test"}'`
4. Check network: if containers, ensure same docker network

### No Books Found for Query

**Issue:** Empty results  
**Possible Causes:**
- Query is too specific or uses wrong language
- Books exist but with different titles
- Scraper issue (timeout, page change)

**Fix:**
1. Test scraper directly: `docker run ... -e SEARCH_QUERY="calculo" ...`
2. Try broader query
3. Check scraper logs in `/data/scrape.log`

### Workflow Hangs on Loop

**Issue:** SplitInBatches doesn't exit  
**Fix:**
- Check if `Function - accumulate_results` returns data
- Verify recommendations count > 0
- Check node connections (loop should have exit path)

## Security Considerations

⚠️ **Important:**

1. **API Keys:** Store OpenAI key in n8n Credentials (encrypted), never hardcode
2. **Webhook URLs:** Validate `reply_webhook` URL before posting (prevent SSRF)
3. **Rate Limiting:** Implement per-user/per-hour quotas to prevent abuse
4. **Library Respect:** Do not use for massive scraping; respect OPAC terms
5. **Data Privacy:** Plans contain user queries; implement data retention policy

## Performance Tuning

| Setting | Default | Recommended | Notes |
|---------|---------|-------------|-------|
| Batch Size | 1 | 1-2 | More = faster but higher load on scraper |
| Scraper Timeout | 60s | 30-90s | Adjust per scraper performance |
| Max Books | 10 | 5-15 | Fewer = faster workflow, broader = more comprehensive |
| Max Pages | 3 | 1-5 | Pages per book search in library |
| Execution Cache | Off | On | Avoid re-querying same book within 1 hour |

## Support & Contribution

- **Issues:** Describe in detail with execution ID
- **Feature Requests:** Specify use case and expected output
- **Improvements:** Welcome! Test thoroughly before PR

## License

Same as parent project (OPAC Scraper)

---

**Last Updated:** 2025-12-24  
**Workflow Version:** 1.0  
**n8n Version Tested:** v1.0+
