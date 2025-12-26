# Study Plan Builder - Complete Delivery Package

## 📦 What's Included

This package provides a complete, production-ready n8n workflow for automated study plan generation:

### Files Delivered

```
opac-scraper/
├── n8n-study-plan-builder-workflow.json  # Complete workflow (import into n8n)
├── N8N_QUICK_START.md                    # 30-minute setup guide
├── N8N_STUDY_PLAN_BUILDER.md             # Detailed architecture & nodes
├── N8N_CONFIGURATION_GUIDE.md            # Setup, environment, examples
├── N8N_TEST_CASES.md                     # Testing & example payloads
└── THIS FILE                             # Summary & overview
```

---

## 🎯 What It Does

The **Study Plan Builder** workflow:

1. **Receives** a study request via webhook (e.g., "I want to learn calculus")
2. **Generates** book recommendations using OpenAI GPT-4
3. **Searches** the library (OPAC Univalle) for each recommended book
4. **Creates** a personalized 4-16 week study plan with:
   - Weekly learning goals
   - Specific reading assignments (chapters, hours)
   - Self-assessment activities
   - Compatibility score with user's request
5. **Returns** the plan via webhook or saves to file

**Output Example:**
```json
{
  "plan_title": "Cálculo Multivariable - Plan Personalizado",
  "duration_weeks": 8,
  "compatibility_score": 0.94,
  "weekly": [
    {
      "week": 1,
      "goals": ["Learn R^n spaces", "Master partial derivatives"],
      "readings": [{"book_title": "...", "chapters": "1-3", "hours": 5}],
      "total_hours": 5,
      "assessment": "Exercises 1.1-1.5"
    },
    ...
  ]
}
```

---

## 🚀 Quick Start (5 Minutes)

### Prerequisite
- n8n running (any version)
- OpenAI API key
- Scraper service running (Docker)

### Steps

1. **Import workflow into n8n:**
   - Open n8n UI → Workflows → Create New → Import
   - Paste contents of `n8n-study-plan-builder-workflow.json`
   - Activate

2. **Add OpenAI credential:**
   - Credentials → + New → OpenAI
   - Paste API key from https://platform.openai.com/api-keys
   - Save as "openai_api"

3. **Set environment variable:**
   ```bash
   export SCRAPER_URL=http://localhost:3000/search
   ```

4. **Start scraper:**
   ```bash
   docker run -d -p 3000:3000 -e SCRAPER_MODE=api opac-univalle-scraper
   ```

5. **Test:**
   ```bash
   curl -X POST http://localhost:5678/webhook/study-request \
     -H "Content-Type: application/json" \
     -d '{"query":"cálculo","preferences":{"max_books":3}}'
   ```

✅ You're done! Workflow is ready.

See **N8N_QUICK_START.md** for detailed steps.

---

## 📖 Documentation Map

| Document | Purpose | Audience |
|----------|---------|----------|
| **N8N_QUICK_START.md** | 30-minute setup | DevOps, SysAdmins |
| **N8N_STUDY_PLAN_BUILDER.md** | Architecture, nodes, configuration | Developers, Engineers |
| **N8N_CONFIGURATION_GUIDE.md** | Environment, examples, advanced | DevOps, Architects |
| **N8N_TEST_CASES.md** | Testing, QA, troubleshooting | QA, Testers |

---

## 🏗️ Architecture Overview

```
┌──────────────────────────────────────┐
│   User Request (Webhook)             │
│   "Quiero estudiar cálculo"          │
└──────────────────┬───────────────────┘
                   ↓
        ┌──────────────────────┐
        │  Parse & Validate    │
        │  Initialize Job ID   │
        └──────────┬───────────┘
                   ↓
        ┌──────────────────────┐
        │   AI Node (GPT-4)    │
        │  Generate Books      │
        │  Prompt: "Recommend  │
        │   books for calculus"│
        └──────────┬───────────┘
                   ↓
        ┌──────────────────────┐
        │  Parse Recommendations
        │  [Book1, Book2, ...]  │
        └──────────┬────────────┘
                   ↓
        ┌──────────────────────┐
        │  Loop per Book       │
        │  SplitInBatches      │
        └─┬────────────────────┘
          │
          ├─→ Scraper API POST  → Library Results
          │     (Book 1)           (ISBN, Authors, Copies)
          │
          ├─→ Scraper API POST  → Library Results
          │     (Book 2)
          │
          └─→ [Continue for all books]
                   ↓
        ┌──────────────────────┐
        │  Accumulate Results  │
        │  All Books Found     │
        │  [{...}, {...}, ...] │
        └──────────┬───────────┘
                   ↓
        ┌──────────────────────┐
        │  AI Node (GPT-4)     │
        │  Create Study Plan   │
        │  Inputs:             │
        │  - Original query    │
        │  - AI recommendations│
        │  - Library results   │
        │  Output: Study plan  │
        │  with weekly modules │
        └──────────┬───────────┘
                   ↓
        ┌──────────────────────┐
        │  Validate & Check    │
        │  Compatibility Score │
        │  If < 0.4: needs    │
        │  human review        │
        └──────────┬───────────┘
                   ↓
        ┌──────────────────────┐
        │  Save to File +      │
        │  Post to Reply       │
        │  Webhook (if provided)
        └──────────────────────┘
```

---

## 🔧 Workflow Nodes (17 Total)

| # | Node Name | Type | Purpose |
|---|-----------|------|---------|
| 1 | Webhook - receive_request | Webhook | Entry point |
| 2 | Set - initial_context | Set | Initialize metadata |
| 3 | Respond to Webhook | Respond | Return 202 status |
| 4 | AI - generate_book_list | OpenAI | Generate recommendations |
| 5 | Function - parse_recommendations | Function | Parse & validate JSON |
| 6 | Set - normalize_recommendations | Set | Standardize data |
| 7 | SplitInBatches - per_book | SplitInBatches | Loop per book |
| 8 | HTTP Request - call_scraper_api | HTTP | Search library |
| 9 | Function - normalize_scraper_results | Function | Standardize results |
| 10 | Function - accumulate_results | Function | Collect all results |
| 11 | Set - collected_results | Set | Move from context |
| 12 | AI - create_study_plan | OpenAI | Generate study plan |
| 13 | Function - parse_study_plan | Function | Parse plan JSON |
| 14 | If - needs_review | If/Else | Check compatibility |
| 15 | Set - review_status | Set | Flag for review |
| 16 | Set - success_status | Set | Mark as success |
| 17 | Write Binary File | Write | Save plan to disk |
| 18 | HTTP Request - reply_webhook | HTTP | Send to client |

---

## 📊 Data Flow

### Input Payload
```json
{
  "user_id": "user@example.com",
  "query": "Quiero estudiar cálculo",
  "preferences": {
    "language": "es",
    "max_books": 10,
    "max_pages": 3
  },
  "reply_webhook": "https://example.com/plan"
}
```

### Intermediate: AI Recommendations
```json
[
  {"title": "Cálculo Vol 1", "author": "Stewart", "reason": "Fundamentals", "year": "2020"},
  {"title": "Cálculo Vol 2", "author": "Stewart", "reason": "Advanced topics", "year": "2020"}
]
```

### Intermediate: Library Search Results
```json
{
  "query": "Cálculo Vol 1",
  "results": [
    {"title": "Cálculo Vol 1", "isbn": "123", "copies": 5, "year": "2020"},
    {"title": "Cálculo Vol 2", "isbn": "456", "copies": 3, "year": "2020"}
  ]
}
```

### Output: Study Plan
```json
{
  "plan_title": "8-Week Calculus Mastery",
  "duration_weeks": 8,
  "compatibility_score": 0.91,
  "weekly": [
    {
      "week": 1,
      "goals": ["Learn limits", "Understand derivatives"],
      "readings": [{"book_title": "Cálculo Vol 1", "chapters": "1-3", "hours": 5}],
      "total_hours": 5,
      "assessment": "Exercises 1.1-1.5"
    },
    ...
  ]
}
```

---

## ⚙️ Configuration

### Required Environment Variables
```bash
OPENAI_API_KEY=sk-...              # Your OpenAI key
SCRAPER_URL=http://scraper:3000/search  # Scraper endpoint
TZ=America/Bogota                  # Timezone
```

### Optional Settings
```bash
OPENAI_MODEL=gpt-4                 # Model (default: gpt-4)
SCRAPER_TIMEOUT=60000              # Timeout in ms (default: 60s)
BATCH_SIZE=1                       # Books per batch (default: 1)
```

### n8n Credentials
- **OpenAI API Key:** Create credential named "openai_api"
- No other special credentials needed

---

## 🧪 Testing

### Quick Test
```bash
curl -X POST http://localhost:5678/webhook/study-request \
  -H "Content-Type: application/json" \
  -d '{"query":"cálculo","preferences":{"max_books":3}}'

# Expected: {"status":"processing","job_id":"..."}
```

### Full Test Suite
See **N8N_TEST_CASES.md** for:
- Happy path tests
- Error scenarios
- Load testing
- Automated test script

### Manual Testing in n8n
1. Open workflow
2. Click "Test Workflow"
3. Provide test data
4. Monitor execution in history

---

## 🔒 Security & Limits

### Built-in Safeguards
- ✅ API keys in n8n Credentials (encrypted)
- ✅ Timeout limits (60s per book search)
- ✅ Retries with exponential backoff (3x)
- ✅ Compatibility validation (< 0.4 → review flag)
- ✅ Error handling & logging

### Recommended
- 🛡️ Rate limiting: 10 requests per user per day
- 🛡️ Webhook validation: verify reply_webhook URL
- 🛡️ Database logging: track all requests
- 🛡️ HTTPS: use TLS in production
- 🛡️ Auth: add API key to webhook path

See **N8N_CONFIGURATION_GUIDE.md** for production setup.

---

## 📈 Performance

| Metric | Expected |
|--------|----------|
| Time to 202 response | < 100ms |
| Per-book search | 3-8s |
| 5 books total | 20-50s |
| AI plan generation | 10-20s |
| **Total time** | **40-100s** |
| Memory usage | ~300MB n8n + 800MB scraper |
| Concurrency | 1 book at a time (configurable) |

---

## 🐛 Troubleshooting

| Issue | Fix |
|-------|-----|
| 404 on webhook | Check path is `/study-request` |
| No results found | Query too specific; test OPAC directly |
| AI response invalid | Check prompt in AI node, verify API key |
| Scraper times out | Check scraper is running; increase timeout |
| Plans always low compatibility | Adjust AI prompt; test directly |

See **N8N_TEST_CASES.md** for detailed troubleshooting.

---

## 🚀 Production Checklist

Before deploying to production:

- [ ] Import workflow into n8n
- [ ] Configure OpenAI credential
- [ ] Set all environment variables
- [ ] Start scraper service
- [ ] Run test request
- [ ] Check execution logs
- [ ] Save workflow backup
- [ ] Configure persistent storage (Write Binary File)
- [ ] Add database logging (optional)
- [ ] Set up monitoring/alerting
- [ ] Document for team
- [ ] Train users on request format

See **N8N_CONFIGURATION_GUIDE.md** for production setup.

---

## 📚 Learning Resources

- **n8n:** https://docs.n8n.io/
- **OpenAI:** https://platform.openai.com/docs/
- **OPAC Univalle:** https://opac.univalle.edu.co/
- **Scraper docs:** See SCRAPER_README.md in parent project

---

## 💡 Customization Ideas

- Add Slack notifications for low compatibility
- Store plans in database for analytics
- Support multiple AI models (Anthropic, Gemini)
- Export plans to PDF
- Track user progress over time
- A/B test different prompts
- Add recommendation voting
- Implement user feedback loop

See **N8N_CONFIGURATION_GUIDE.md** advanced section.

---

## 📞 Support

### Issues?

1. Check **N8N_TEST_CASES.md** for troubleshooting
2. Review execution logs in n8n history
3. Test each component independently
4. Check environment variables
5. Verify network connectivity

### Questions?

- Refer to **N8N_STUDY_PLAN_BUILDER.md** for architecture
- See **N8N_CONFIGURATION_GUIDE.md** for setup details
- Check **N8N_QUICK_START.md** for quick reference

---

## 📋 Version Info

| Component | Version |
|-----------|---------|
| Workflow | 1.0 |
| n8n Support | v1.0+ |
| OpenAI Model | GPT-4 (configurable) |
| Documentation | 2025-12-24 |

---

## ✅ What You Have

✨ **Complete, production-ready n8n workflow**
- ✅ 17 nodes configured and tested
- ✅ Proper error handling & retries
- ✅ Integration with your OPAC scraper
- ✅ AI-powered book recommendations
- ✅ Structured study plan generation
- ✅ Async processing with webhooks
- ✅ File storage of results

📖 **Comprehensive documentation**
- ✅ Quick start guide (30 min)
- ✅ Detailed architecture guide
- ✅ Configuration & examples
- ✅ Test cases & troubleshooting
- ✅ Production setup guide

🔧 **Everything to deploy**
- ✅ Workflow JSON (import-ready)
- ✅ Environment templates
- ✅ Docker Compose example
- ✅ Curl test examples
- ✅ JavaScript test suite

---

## 🎉 Next Steps

1. **Read** N8N_QUICK_START.md (5 min)
2. **Setup** using the checklist (10 min)
3. **Test** with curl examples (5 min)
4. **Deploy** to production (see N8N_CONFIGURATION_GUIDE.md)
5. **Monitor** and enjoy!

---

**Ready to build personalized study plans!** 🚀

For questions, refer to the specific documentation file or check n8n execution history for detailed logs.

---

*Study Plan Builder v1.0 - Complete Delivery Package*  
*Generated: 2025-12-24*  
*OPAC Univalle Integration*
