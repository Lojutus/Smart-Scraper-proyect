# Study Plan Builder - Test Cases & Examples

## Request/Response Examples

### Example 1: Spanish - Calculus Student

**Request:**
```bash
curl -X POST http://localhost:5678/webhook/study-request \
  -H "Content-Type: application/json" \
  -d '{
    "user_id": "est001@univalle.edu.co",
    "query": "Necesito dominar cálculo multivariable para mis cursos de ingeniería. Tengo 8 semanas disponibles y quiero ejercicios prácticos.",
    "preferences": {
      "language": "es",
      "max_books": 8,
      "max_pages": 3
    }
  }'
```

**Immediate Response (202):**
```json
{
  "status": "processing",
  "job_id": "9e8d4c3b-2a1f-4e6d-8b9c-1a2d3e4f5g6h"
}
```

**Workflow Execution Steps:**

1. **Generate Books** (AI) → Returns:
   ```json
   [
     {"title":"Cálculo multivariable","author":"Anton, Howard","reason":"Cobertura completa con aplicaciones","approx_year":"2009"},
     {"title":"Cálculo en una variable","author":"Angulo Vallejo, Alfredo","reason":"Fundamentos para transición a multivariable","approx_year":"2004"}
   ]
   ```

2. **Search Library** (per book via scraper) → Returns:
   ```json
   {
     "query": "Cálculo multivariable",
     "pages_scraped": 1,
     "total_results": 3,
     "results": [
       {
         "title": "Cálculo multivariable (v2)",
         "authors": "Anton, Howard; Bivens, Irl; Davis, Stephen",
         "isbn": "9786070501197",
         "year": "2009",
         "copies": 1
       },
       {
         "title": "Cálculo : trascendentes tempranas",
         "authors": "Anton, Howard; Bivens, Irl; Davis, Stephen",
         "isbn": "9786070500794",
         "year": "2009",
         "copies": 2
       }
     ]
   }
   ```

3. **Create Plan** (AI) → Returns:
   ```json
   {
     "plan_title": "Dominio de Cálculo Multivariable en 8 Semanas",
     "duration_weeks": 8,
     "compatibility_score": 0.91,
     "weekly": [
       {
         "week": 1,
         "goals": ["Conceptos fundamentales de R^n", "Topología básica", "Funciones multivariables"],
         "readings": [
           {
             "book_title": "Cálculo multivariable (v2)",
             "chapters": "1-2",
             "hours": 5,
             "notes": "Introducción a espacios euclidianos"
           }
         ],
         "total_hours": 5,
         "assessment": "Ejercicios 1.1-1.4"
       }
     ]
   }
   ```

**Final Response (via webhook if provided or in n8n):**
```json
{
  "job_id": "9e8d4c3b-2a1f-4e6d-8b9c-1a2d3e4f5g6h",
  "timestamp": "2025-12-24T16:45:30.000Z",
  "original_query": "Necesito dominar cálculo multivariable...",
  "status": "success",
  "plan": {...full plan...},
  "compatibility_score": 0.91,
  "all_results": [...]
}
```

---

### Example 2: English - Machine Learning Preparation

**Request:**
```bash
curl -X POST http://localhost:5678/webhook/study-request \
  -H "Content-Type: application/json" \
  -d '{
    "user_id": "john.doe@company.com",
    "query": "Prepare for machine learning: I need strong linear algebra and calculus foundations. I have 12 weeks.",
    "preferences": {
      "language": "en",
      "max_books": 10,
      "max_pages": 4
    },
    "reply_webhook": "https://webhook.site/abc123xyz789"
  }'
```

**Immediate Response:**
```json
{
  "status": "processing",
  "job_id": "a1b2c3d4-e5f6-4g7h-8i9j-0k1l2m3n4o5p"
}
```

**AI Recommendations Generated:**
```json
[
  {
    "title": "Linear Algebra and Its Applications",
    "author": "David C. Lay",
    "reason": "Essential for understanding matrices, eigenvalues, SVD in ML",
    "approx_year": "2015"
  },
  {
    "title": "Cálculo : trascendentes tempranas",
    "author": "Anton, Howard",
    "reason": "Optimization, gradients, and backpropagation fundamentals",
    "approx_year": "2009"
  },
  {
    "title": "Probability and Statistics for Machine Learning",
    "author": "Kevin P. Murphy",
    "reason": "Bayesian methods and distributions for ML",
    "approx_year": "2012"
  }
]
```

**Library Results for "Linear Algebra":**
```json
{
  "query": "Linear Algebra",
  "pages_scraped": 2,
  "total_results": 5,
  "results": [
    {
      "title": "Cálculo con funciones de una variable",
      "authors": "Apóstol, Tom Mike",
      "isbn": "8429150021",
      "year": "1972",
      "copies": 31
    }
  ]
}
```

**Final Study Plan (Webhook Response):**
```json
{
  "job_id": "a1b2c3d4-e5f6-4g7h-8i9j-0k1l2m3n4o5p",
  "timestamp": "2025-12-24T17:00:15.000Z",
  "original_query": "Prepare for machine learning...",
  "status": "success",
  "plan": {
    "plan_title": "12-Week ML Foundations Bootcamp",
    "duration_weeks": 12,
    "compatibility_score": 0.87,
    "selected_books": [
      {
        "title": "Cálculo con funciones de una variable",
        "authors": "Apóstol, Tom Mike",
        "isbn": "8429150021",
        "year": "1972",
        "copies": 31,
        "rationale": "Strong foundation in calculus with rigorous proofs and applications"
      }
    ],
    "weekly": [
      {
        "week": 1,
        "goals": [
          "Review single-variable calculus fundamentals",
          "Understand limits and continuity rigorously",
          "Master derivatives and applications"
        ],
        "readings": [
          {
            "book_title": "Cálculo con funciones de una variable",
            "chapters": "1-3",
            "hours": 6,
            "notes": "Focus on derivative rules and chain rule for ML optimization"
          }
        ],
        "total_hours": 6,
        "assessment": "Prove limit definitions, solve optimization problems"
      },
      {
        "week": 2,
        "goals": [
          "Master multivariable derivatives",
          "Understand partial derivatives and gradients",
          "Apply chain rule in multivariable context"
        ],
        "readings": [
          {
            "book_title": "Cálculo con funciones de una variable",
            "chapters": "4-5",
            "hours": 7,
            "notes": "Transition to multivariable (Jacobian, Hessian concepts)"
          }
        ],
        "total_hours": 7,
        "assessment": "Compute gradients for functions, understand vector calculus"
      }
    ],
    "summary": "This 12-week bootcamp bridges classical calculus with ML requirements. Weeks 1-4 establish rigorous calculus foundations, weeks 5-8 introduce linear algebra concepts through calculus lens, and weeks 9-12 apply everything to actual ML algorithms and optimization problems. Each week includes 6-8 hours of study with problem-solving emphasis."
  },
  "compatibility_score": 0.87,
  "all_results": [
    {
      "title": "Cálculo con funciones de una variable",
      "authors": "Apóstol, Tom Mike",
      "isbn": "8429150021",
      "year": "1972",
      "copies": 31,
      "type": "Libros",
      "source_recommendation": "Cálculo : trascendentes tempranas"
    }
  ]
}
```

---

### Example 3: Needs Review - Low Compatibility

**Request:**
```bash
curl -X POST http://localhost:5678/webhook/study-request \
  -H "Content-Type: application/json" \
  -d '{
    "user_id": "prof@university.edu",
    "query": "Quantum field theory advanced concepts with topological focus",
    "preferences": {
      "language": "en",
      "max_books": 15,
      "max_pages": 5
    }
  }'
```

**Immediate Response:**
```json
{
  "status": "processing",
  "job_id": "q1w2e3r4-t5y6-7u8i-9o0p-1a2s3d4f5g6h"
}
```

**Library Search Results:**
- All AI recommended books search OPAC → 0 results (specialized topic)
- No compatible books found in library

**AI Plan Response:**
```json
{
  "plan_title": null,
  "duration_weeks": 0,
  "compatibility_score": 0.15,
  "selected_books": [],
  "weekly": [],
  "summary": "The requested topic (quantum field theory, topological concepts) is highly specialized and not well-represented in the general university library catalog (OPAC Univalle). Recommended: consult academic databases (arXiv, ProQuest), request interlibrary loan, or contact physics department faculty."
}
```

**Final Status (Flagged for Review):**
```json
{
  "job_id": "q1w2e3r4-t5y6-7u8i-9o0p-1a2s3d4f5g6h",
  "timestamp": "2025-12-24T17:15:45.000Z",
  "original_query": "Quantum field theory...",
  "status": "needs_review",
  "reason": "Low compatibility score or no results found. Review needed.",
  "compatibility_score": 0.15,
  "plan": {...as above...},
  "all_results": []
}
```

**Optional: Alert Sent to Slack**
```
:warning: Study plan needs review!
Job ID: q1w2e3r4-t5y6-7u8i-9o0p-1a2s3d4f5g6h
Compatibility: 0.15
Query: Quantum field theory advanced concepts...
```

---

## Test Cases (Automated Testing)

### Test Case 1: Happy Path - Spanish

**Input:**
```json
{
  "user_id": "test@test.com",
  "query": "cálculo",
  "preferences": {"max_books": 3, "max_pages": 1}
}
```

**Expected Output:**
- ✅ Status: 202 Accepted
- ✅ Job ID returned
- ✅ Execution completes within 60 seconds
- ✅ Plan contains weekly array (non-empty)
- ✅ Compatibility score > 0.5
- ✅ Files saved: `study-plan-<job_id>.json`

**Assertion:**
```javascript
assert.equal(response.status, 202);
assert(response.body.job_id);
assert(plan.weekly.length > 0);
assert(plan.compatibility_score > 0.5);
```

---

### Test Case 2: No Library Results

**Input:**
```json
{
  "user_id": "test@test.com",
  "query": "astrophysics quantum entanglement tensor networks",
  "preferences": {"max_books": 5}
}
```

**Expected Output:**
- ✅ Status: 202 Accepted
- ✅ Plan has compatibility_score < 0.4
- ✅ Status flagged as `"needs_review"`
- ✅ All_results array is empty

**Assertion:**
```javascript
assert.equal(plan.status, "needs_review");
assert(plan.compatibility_score < 0.4);
assert.equal(plan.all_results.length, 0);
```

---

### Test Case 3: Scraper Timeout & Retry

**Setup:** Kill scraper service  
**Input:** Normal request with 3 books

**Expected Output:**
- ✅ HTTP node retries 3 times (with exponential backoff)
- ✅ Request timeout after 180 seconds total
- ✅ Execution fails gracefully
- ✅ Error logged in n8n history

**Assertion:**
```javascript
assert.equal(execution.status, "error");
assert(execution.error.message.includes("timeout"));
```

---

### Test Case 4: Invalid AI Response

**Setup:** Mock OpenAI to return non-JSON  
**Input:** Normal request

**Expected Output:**
- ✅ Function node catches error
- ✅ Status set to `"error"`
- ✅ Raw response stored for debugging
- ✅ Execution doesn't crash

**Assertion:**
```javascript
assert.equal(result.status, "error");
assert(result.raw_response);
```

---

### Test Case 5: With Reply Webhook

**Input:**
```json
{
  "user_id": "test@test.com",
  "query": "cálculo",
  "reply_webhook": "https://webhook.site/unique-id",
  "preferences": {"max_books": 2}
}
```

**Expected Output:**
- ✅ Status: 202 returned to original request
- ✅ Plan POSTed to reply_webhook within 5 minutes
- ✅ Reply webhook receives:
  - `job_id`
  - `status: "success"` or `"needs_review"`
  - Full `plan` object

**Assertion:**
```javascript
assert.equal(immediateResponse.status, 202);
await sleep(5000); // Wait for async processing
const webhookCall = await getWebhookSite.getRequests();
assert(webhookCall.length > 0);
assert(webhookCall[0].body.plan);
```

---

## Testing Script (Node.js)

```javascript
#!/usr/bin/env node

const axios = require('axios');

const BASE_URL = process.env.N8N_URL || 'http://localhost:5678';
const WEBHOOK_PATH = '/webhook/study-request';

const testCases = [
  {
    name: 'Test 1: Basic Spanish Query',
    payload: {
      user_id: 'test1@test.com',
      query: 'cálculo multivariable',
      preferences: { language: 'es', max_books: 3, max_pages: 1 }
    }
  },
  {
    name: 'Test 2: English with Webhook',
    payload: {
      user_id: 'test2@test.com',
      query: 'calculus foundations',
      preferences: { language: 'en', max_books: 4, max_pages: 2 },
      reply_webhook: 'https://webhook.site/test123'
    }
  },
  {
    name: 'Test 3: Specialized Topic (Low Compatibility)',
    payload: {
      user_id: 'test3@test.com',
      query: 'quantum gravity string theory',
      preferences: { language: 'en', max_books: 10, max_pages: 5 }
    }
  }
];

async function runTests() {
  console.log('Starting Study Plan Builder Tests\n');
  console.log(`Target: ${BASE_URL}${WEBHOOK_PATH}\n`);

  for (const test of testCases) {
    console.log(`Running: ${test.name}`);
    
    try {
      const response = await axios.post(`${BASE_URL}${WEBHOOK_PATH}`, test.payload);
      
      console.log(`✅ Status: ${response.status}`);
      console.log(`✅ Job ID: ${response.data.job_id}`);
      console.log(`✅ Status: ${response.data.status}`);
      
      // Wait for workflow to process
      const jobId = response.data.job_id;
      await new Promise(r => setTimeout(r, 2000));
      
      // Check execution
      const execResponse = await axios.get(
        `${BASE_URL}/api/v1/executions/${jobId}`,
        { headers: { Authorization: `Bearer ${process.env.N8N_API_KEY}` } }
      );
      
      const execution = execResponse.data;
      console.log(`✅ Execution Status: ${execution.status}`);
      
      if (execution.data) {
        console.log(`✅ Plan Status: ${execution.data.status}`);
        console.log(`✅ Compatibility: ${execution.data.compatibility_score}`);
      }
      
    } catch (error) {
      console.error(`❌ Error: ${error.message}`);
      if (error.response?.data) {
        console.error(`   Response: ${JSON.stringify(error.response.data)}`);
      }
    }
    
    console.log('---\n');
  }
  
  console.log('Tests completed!');
}

runTests().catch(console.error);
```

**Run:**
```bash
NODE_ENV=test N8N_API_KEY=your_key node test-cases.js
```

---

## Performance Testing

### Load Test (1 concurrent request)

```bash
ab -n 1 -c 1 \
  -p payload.json \
  -T application/json \
  http://localhost:5678/webhook/study-request
```

### Response Time Benchmark

```bash
for i in {1..5}; do
  echo "Request $i..."
  time curl -X POST http://localhost:5678/webhook/study-request \
    -H "Content-Type: application/json" \
    -d '{"query":"cálculo","preferences":{"max_books":3}}'
  echo ""
done
```

**Expected:**
- Time to 202 response: < 100ms
- Time to completed plan: 40-100 seconds

---

## Error Scenario Testing

### Scenario 1: Scraper Unreachable

1. Stop scraper: `docker stop opac-scraper`
2. Send request
3. Observe: Retries 3 times, then fails with error

### Scenario 2: Invalid OpenAI Key

1. Set: `OPENAI_API_KEY=invalid`
2. Send request
3. Observe: Error on first AI node

### Scenario 3: Malformed Payload

```bash
curl -X POST http://localhost:5678/webhook/study-request \
  -H "Content-Type: application/json" \
  -d '{"invalid":"payload"}'
```

Expected: Continues (missing fields use defaults)

---

## Troubleshooting Test Results

| Issue | Root Cause | Fix |
|-------|-----------|-----|
| Always times out | Scraper API not responding | Start scraper, check URL |
| AI returns garbage | Model misconfigured | Verify API key, test model directly |
| No files saved | Wrong write path | Check `Write Binary File` node settings |
| Webhook never posted | Network issue, wrong URL | Test webhook URL separately, check firewall |
| Compatibility always low | AI prompt misaligned | Adjust prompt, test AI output directly |

---

**Document Version:** 1.0  
**Last Updated:** 2025-12-24
