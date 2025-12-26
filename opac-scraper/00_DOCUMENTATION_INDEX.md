# OPAC Univalle Scraper + n8n Study Plan Builder - Complete Documentation

## 📑 Documentation Index

Welcome! This folder contains everything you need to:
1. **Scrape** the OPAC Univalle library catalog (automated book search)
2. **Build** personalized study plans using AI and library data
3. **Integrate** both components into n8n workflow automation

---

## 🚀 Quick Navigation

### For Complete Beginners
1. Start here: **[N8N_QUICK_START.md](N8N_QUICK_START.md)** (5 min read)
   - 30-minute setup from zero
   - Copy-paste commands
   - Quick test examples

### For Developers / DevOps
1. Read: **[N8N_README.md](N8N_README.md)** (overview)
2. Setup: **[N8N_STUDY_PLAN_BUILDER.md](N8N_STUDY_PLAN_BUILDER.md)** (architecture)
3. Configure: **[N8N_CONFIGURATION_GUIDE.md](N8N_CONFIGURATION_GUIDE.md)** (advanced)
4. Test: **[N8N_TEST_CASES.md](N8N_TEST_CASES.md)** (QA)

### For Scraper Integration
1. Start with: **[README.md](README.md)** (scraper documentation)
2. Setup: **[QUICK_START.md](QUICK_START.md)** (Docker setup)
3. API docs: **[scraper-api.js](scraper-api.js)** (REST API server)

---

## 📦 What's What

### Scraper Files
```
scraper.js                  → Main scraper implementation
scraper-api.js             → REST API wrapper for n8n
Dockerfile                 → Standard Docker image
Dockerfile.alpine          → Lightweight Alpine version
docker-compose.yml         → Multi-container setup
package.json               → Node.js dependencies
.env.example              → Environment variables template
```

### n8n Workflow
```
n8n-study-plan-builder-workflow.json  → Complete workflow (import this!)
```

### Documentation
```
N8N_README.md                    → Overview & what it does
N8N_QUICK_START.md              → 30-minute setup
N8N_STUDY_PLAN_BUILDER.md       → Detailed node architecture
N8N_CONFIGURATION_GUIDE.md      → Advanced setup & examples
N8N_TEST_CASES.md               → Testing & troubleshooting
```

---

## 🎯 What Each Component Does

### OPAC Scraper
**Purpose:** Automated book search in university library

**Features:**
- ✅ Searches OPAC Univalle catalog
- ✅ Extracts book details (title, author, ISBN, copies)
- ✅ Handles pagination (multiple result pages)
- ✅ Rate-limited requests (respectful scraping)
- ✅ JSON output format
- ✅ Comprehensive error handling & logging

**Usage:**
```bash
# Docker CLI mode
docker run -e SEARCH_QUERY="cálculo" -v ./data:/data opac-univalle-scraper

# HTTP API mode
docker run -p 3000:3000 -e SCRAPER_MODE=api opac-univalle-scraper
curl -X POST http://localhost:3000/search -d '{"query":"cálculo"}'
```

### Study Plan Builder Workflow
**Purpose:** Create personalized learning plans

**Flow:**
1. User sends study request (e.g., "Learn calculus in 8 weeks")
2. AI (GPT-4) generates book recommendations
3. Scraper searches library for each book
4. Results are normalized and aggregated
5. AI creates detailed study plan with:
   - Weekly schedule
   - Reading assignments
   - Learning goals
   - Self-assessment activities
6. Plan is saved & returned to user

**Example Output:**
```json
{
  "plan_title": "8-Week Calculus Mastery",
  "duration_weeks": 8,
  "compatibility_score": 0.91,
  "weekly": [
    {
      "week": 1,
      "goals": ["Learn limits", "Master derivatives"],
      "readings": [{"title": "Cálculo", "chapters": "1-3", "hours": 5}],
      "total_hours": 5
    }
  ]
}
```

---

## 🛠️ System Requirements

### Minimum
- Docker & Docker Compose
- Node.js 18+
- OpenAI API key (for Study Plan Builder)
- Internet connection

### Recommended
- 2+ CPU cores
- 2GB RAM
- 10GB disk space
- Stable network

---

## 📋 Quick Setup Checklist

### Option 1: Just Scraper (10 min)
- [ ] Read: [README.md](README.md)
- [ ] Run: `docker run opac-univalle-scraper`
- [ ] Test: `docker run -e SEARCH_QUERY="calculo" opac-univalle-scraper`

### Option 2: Scraper + HTTP API (15 min)
- [ ] Read: [README.md](README.md) + [scraper-api.js](scraper-api.js)
- [ ] Run: `docker run -p 3000:3000 -e SCRAPER_MODE=api opac-univalle-scraper`
- [ ] Test: `curl -X POST http://localhost:3000/search -d '{"query":"test"}'`

### Option 3: Full Setup (30 min)
- [ ] Read: [N8N_QUICK_START.md](N8N_QUICK_START.md)
- [ ] Import workflow into n8n
- [ ] Configure OpenAI credential
- [ ] Start scraper & n8n
- [ ] Test with curl
- [ ] View results

---

## 📚 Document Descriptions

### [N8N_QUICK_START.md](N8N_QUICK_START.md)
**When:** First time setup  
**Length:** 5 minutes  
**Contains:**
- 30-minute setup instructions
- Copy-paste commands
- Docker Compose example
- Quick curl tests
- Troubleshooting checklist

### [N8N_README.md](N8N_README.md)
**When:** Overview & architecture  
**Length:** 10 minutes  
**Contains:**
- What the workflow does
- Block diagram
- Node list (17 nodes)
- Data flow examples
- Security & performance
- Troubleshooting guide

### [N8N_STUDY_PLAN_BUILDER.md](N8N_STUDY_PLAN_BUILDER.md)
**When:** Deep dive into workflow  
**Length:** 30 minutes  
**Contains:**
- Complete architecture
- Detailed node explanations
- Environment variables
- Setup instructions
- Output format spec
- Error handling
- Production tuning
- Advanced customization

### [N8N_CONFIGURATION_GUIDE.md](N8N_CONFIGURATION_GUIDE.md)
**When:** Production setup & customization  
**Length:** 30 minutes  
**Contains:**
- Environment setup
- Docker Compose templates
- API request examples (curl, Python)
- Expected output formats
- Node configuration details
- Monitoring & debugging
- Performance benchmarks
- Advanced features

### [N8N_TEST_CASES.md](N8N_TEST_CASES.md)
**When:** Testing & troubleshooting  
**Length:** 20 minutes  
**Contains:**
- Real request/response examples
- Test case scenarios
- Load testing guides
- Error scenario testing
- JavaScript test script
- Performance testing
- Troubleshooting table

### [README.md](README.md)
**When:** Scraper-only documentation  
**Length:** 15 minutes  
**Contains:**
- Scraper overview
- Features & capabilities
- Installation
- Usage examples
- Configuration
- Docker setup
- Troubleshooting

---

## 🔄 Integration Diagram

```
┌─────────────────────────────────────────────────────────┐
│                      User Application                    │
│                  (Website, API, etc.)                    │
└────────────────────────┬────────────────────────────────┘
                         │
                         ↓ (HTTP POST /webhook/study-request)
                         │
        ┌────────────────────────────────────┐
        │       n8n Workflow Server          │
        │   (Study Plan Builder)             │
        │                                    │
        │  1. Parse user request             │
        │  2. Call OpenAI (recommendations)  │
        │  3. Loop: Call Scraper API         │
        │  4. Aggregate results              │
        │  5. Call OpenAI (plan creation)    │
        │  6. Validate & save                │
        │  7. Return via webhook             │
        │                                    │
        └─────────┬──────────────────────────┘
                  │
        ┌─────────┴──────────┐
        ↓                    ↓
    ┌─────────┐         ┌──────────────┐
    │ OpenAI  │         │ OPAC Scraper │
    │  API    │         │   (Docker)   │
    │(GPT-4)  │         │  HTTP Server │
    └─────────┘         │   (Port 3000)│
                        │              │
                        │ Searches:    │
                        │ - OPAC URL   │
                        │ - Parses     │
                        │ - Returns    │
                        │   results    │
                        └──────────────┘
                              │
                              ↓
                    ┌──────────────────┐
                    │ opac.univalle    │
                    │ .edu.co          │
                    │ (Live Library)   │
                    └──────────────────┘
```

---

## 📈 Processing Timeline

```
User Request
    ↓ (0s)
[202 OK] Response to client
    ↓ (1s) Parse request + generate recommendations
AI generates book list
    ↓ (5-15s)
Loop: Search library for each book
    ├─ Book 1 scrape: 3-8s
    ├─ Book 2 scrape: 3-8s
    ├─ Book 3 scrape: 3-8s
    └─ ... (configurable number)
    ↓ (20-50s total for 5 books)
Aggregate all results
    ↓ (1s)
AI creates study plan
    ↓ (10-20s)
Validate & check compatibility
    ↓ (1s)
Save to file + POST to webhook
    ↓ (1-2s)
COMPLETE (40-100s total)
```

---

## 🆘 Troubleshooting Quick Links

| Problem | Solution |
|---------|----------|
| Scraper won't start | [README.md](README.md) - Installation section |
| n8n webhook 404 | [N8N_QUICK_START.md](N8N_QUICK_START.md) - Step 5 |
| No library results | [N8N_TEST_CASES.md](N8N_TEST_CASES.md) - Error scenarios |
| OpenAI key error | [N8N_CONFIGURATION_GUIDE.md](N8N_CONFIGURATION_GUIDE.md) - Setup section |
| Timeout issues | [N8N_CONFIGURATION_GUIDE.md](N8N_CONFIGURATION_GUIDE.md) - Performance tuning |
| JSON parse errors | [N8N_TEST_CASES.md](N8N_TEST_CASES.md) - Troubleshooting |

---

## 🚀 Common Workflows

### Workflow 1: Just Test the Scraper
```bash
# 1. Start scraper
docker run -e SEARCH_QUERY="cálculo" -v ./data:/data opac-univalle-scraper

# 2. Check results
cat ./data/results.json
```

### Workflow 2: Run Scraper as HTTP API
```bash
# 1. Start API
docker run -d -p 3000:3000 -e SCRAPER_MODE=api opac-univalle-scraper

# 2. Search
curl -X POST http://localhost:3000/search \
  -H "Content-Type: application/json" \
  -d '{"query":"cálculo"}'
```

### Workflow 3: Full Study Plan Builder
```bash
# 1. Import workflow into n8n
# 2. Configure OpenAI credential
# 3. Set SCRAPER_URL env var
# 4. Send request
curl -X POST http://localhost:5678/webhook/study-request \
  -H "Content-Type: application/json" \
  -d '{"query":"cálculo","preferences":{"max_books":5}}'

# 5. Wait 1-2 minutes
# 6. Check results in n8n execution history
```

---

## 📊 Project Statistics

| Metric | Value |
|--------|-------|
| Total files | 30+ |
| Scraper lines | ~600 |
| n8n workflow nodes | 17 |
| Documentation pages | 6 |
| Example request payloads | 10+ |
| Test cases | 5+ |
| Supported languages | ES, EN |
| Library tested | OPAC Univalle |

---

## 🔐 Security Notes

✅ **Safe:**
- Public library scraping (no authentication needed)
- Rate limited (respectful)
- No passwords stored
- API keys encrypted in n8n

⚠️ **Warning:**
- OPAC Univalle ToS: only for legitimate research/study
- Don't use for commercial purposes
- Don't scrape beyond reasonable limits

---

## 🤝 Contributing

Found an issue or have an improvement?

1. Check if it's documented
2. Test the scenario
3. File issue with:
   - Description
   - Steps to reproduce
   - Expected vs actual output
   - Environment details

---

## 📞 Support Resources

### Documentation
- Architecture: [N8N_STUDY_PLAN_BUILDER.md](N8N_STUDY_PLAN_BUILDER.md)
- Setup: [N8N_QUICK_START.md](N8N_QUICK_START.md)
- Troubleshooting: [N8N_TEST_CASES.md](N8N_TEST_CASES.md)

### External
- n8n: https://docs.n8n.io/
- OpenAI: https://platform.openai.com/docs/
- Docker: https://docs.docker.com/

---

## 📝 License

Same as parent project. See LICENSE file in project root.

---

## 📋 Checklist: Before Going Live

- [ ] Read [N8N_QUICK_START.md](N8N_QUICK_START.md)
- [ ] Set up scraper
- [ ] Import n8n workflow
- [ ] Configure OpenAI
- [ ] Test with curl
- [ ] Check n8n logs
- [ ] Verify file storage
- [ ] Test error handling
- [ ] Document for team
- [ ] Set up monitoring
- [ ] Create backup

---

## 🎉 You're All Set!

Pick your starting point:
- **5 minutes:** [N8N_QUICK_START.md](N8N_QUICK_START.md)
- **15 minutes:** [README.md](README.md)
- **30 minutes:** [N8N_STUDY_PLAN_BUILDER.md](N8N_STUDY_PLAN_BUILDER.md)
- **Deep dive:** [N8N_CONFIGURATION_GUIDE.md](N8N_CONFIGURATION_GUIDE.md)

---

**Last Updated:** 2025-12-24  
**Version:** 1.0 (Complete & Production Ready)  
**Status:** ✅ Ready for Deployment
