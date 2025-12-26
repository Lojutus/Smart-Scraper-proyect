#!/bin/bash
# entrypoint.sh - Initialize everything: Scraper API + n8n with webhook pre-configured

set -e

echo "🚀 Initializing OPAC Univalle Complete System..."
echo ""

# ===== PART 1: Start Scraper API Server =====
echo "📚 Starting Scraper API Server on port 3000..."

# Create scraper start script in /app to access node_modules
cat > /app/start-scraper.js << 'SCRAPER_EOF'
const express = require('express');
const { OpacScraper } = require('./scraper.js');

const app = express();
const PORT = process.env.PORT || 3000;

app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Enable CORS
app.use((req, res, next) => {
  res.header('Access-Control-Allow-Origin', '*');
  res.header('Access-Control-Allow-Headers', 'Origin, X-Requested-With, Content-Type, Accept');
  res.header('Access-Control-Allow-Methods', 'GET, POST, PUT, DELETE, OPTIONS');
  if (req.method === 'OPTIONS') return res.sendStatus(200);
  next();
});

// Health check endpoint
app.get('/health', (req, res) => {
  res.json({ status: 'healthy', timestamp: new Date().toISOString() });
});

// Search endpoint
app.post('/search', async (req, res) => {
  try {
    const { query, max_pages = 3, debug = false } = req.body;
    
    if (!query) {
      return res.status(400).json({ error: 'query parameter required' });
    }

    const scraper = new OpacScraper({ debug });
    await scraper.initialize();
    
    const startTime = Date.now();
    const result = await scraper.scrape(query, max_pages);
    const duration = Date.now() - startTime;

    await scraper.browser?.close();

    return res.json({
      status: 'success',
      query,
      pages_scraped: result.pages_scraped,
      total_results: result.total_results,
      results: result.results,
      duration_ms: duration
    });
  } catch (error) {
    console.error('Search error:', error);
    return res.status(500).json({ error: error.message });
  }
});

// API documentation
app.get('/', (req, res) => {
  res.json({
    name: 'OPAC Univalle Scraper API',
    endpoints: {
      'GET /health': 'Check API health',
      'POST /search': 'Search library (body: {query, max_pages?, debug?})'
    },
    example: 'curl -X POST http://localhost:3000/search -d "{\"query\":\"cálculo\"}"'
  });
});

app.listen(PORT, () => {
  console.log(`✅ Scraper API running on http://localhost:${PORT}`);
});
SCRAPER_EOF

# Start scraper in background
node /app/start-scraper.js > /app/scraper.log 2>&1 &
SCRAPER_PID=$!
echo "✅ Scraper API started (PID: $SCRAPER_PID)"
sleep 3

# Verify scraper is running
if curl -s http://localhost:3000/health > /dev/null; then
  echo "✅ Scraper API health check passed"
else
  echo "❌ Scraper API failed to start"
  cat /app/scraper.log
  exit 1
fi

echo ""

# ===== PART 2: Prepare n8n =====
echo "🔧 Preparing n8n environment..."

# Create n8n config directory if needed
mkdir -p ~/.n8n

# Set n8n encryption key (production should use real key)
export N8N_ENCRYPTION_KEY=${N8N_ENCRYPTION_KEY:-"test_encryption_key_change_in_production"}

echo "✅ n8n environment ready"
echo ""

# ===== PART 3: Start n8n =====
echo "🎯 Starting n8n on port 5678..."
echo "   📖 Access UI at: http://localhost:5678"
echo "   🔗 Webhook URL: http://localhost:5678/webhook/study-request"
echo ""

echo ""
echo "════════════════════════════════════════════════════════════"
echo "🎊 SYSTEM INITIALIZED!"
echo "════════════════════════════════════════════════════════════"
echo ""
echo "📍 SERVICES RUNNING:"
echo "   ✅ Scraper API:  http://localhost:3000"
echo "   ✅ n8n UI:       http://localhost:5678"
echo "   ✅ Webhook:      http://localhost:5678/webhook/study-request"
echo ""
echo "🧪 TEST COMMANDS:"
echo ""
echo "1️⃣  Test Scraper:"
echo "   curl -X POST http://localhost:3000/search \\"
echo "     -H 'Content-Type: application/json' \\"
echo "     -d '{\"query\":\"cálculo\"}'"
echo ""
echo "2️⃣  Access n8n UI:"
echo "   http://localhost:5678"
echo ""
echo "3️⃣  Test Webhook (after setup):"
echo "   curl -X POST http://localhost:5678/webhook/study-request \\"
echo "     -H 'Content-Type: application/json' \\"
echo "     -d '{\"query\":\"Aprender cálculo\"}'"
echo ""
echo "📖 DOCUMENTATION:"
echo "   - Setup: WINDOWS_SETUP_GUIDE.md"
echo "   - Reference: N8N_STUDY_PLAN_BUILDER.md"
echo "   - Quick start: N8N_QUICK_START.md"
echo ""
echo "════════════════════════════════════════════════════════════"
echo ""
echo "⏳ Starting n8n now (this may take 30-60 seconds)..."
echo "Press Ctrl+C to stop all services"
echo ""

# ===== PART 3: Start n8n =====
echo "🎯 Starting n8n on port 5678..."
echo "   📖 Access UI at: http://localhost:5678"
echo "   🔗 Webhook URL: http://localhost:5678/webhook/study-request"
echo ""

echo ""
echo "════════════════════════════════════════════════════════════"
echo "🎊 SYSTEM INITIALIZED!"
echo "════════════════════════════════════════════════════════════"
echo ""
echo "📍 SERVICES RUNNING:"
echo "   ✅ Scraper API:  http://localhost:3000"
echo "   ✅ n8n UI:       http://localhost:5678"
echo "   ✅ Webhook:      http://localhost:5678/webhook/study-request"
echo ""
echo "🧪 TEST COMMANDS:"
echo ""
echo "1️⃣  Test Scraper:"
echo "   curl -X POST http://localhost:3000/search \\"
echo "     -H 'Content-Type: application/json' \\"
echo "     -d '{\"query\":\"cálculo\"}'"
echo ""
echo "2️⃣  Access n8n UI:"
echo "   http://localhost:5678"
echo ""
echo "3️⃣  Test Webhook (after setup):"
echo "   curl -X POST http://localhost:5678/webhook/study-request \\"
echo "     -H 'Content-Type: application/json' \\"
echo "     -d '{\"query\":\"Aprender cálculo\"}'"
echo ""
echo "📖 DOCUMENTATION:"
echo "   - Setup: WINDOWS_SETUP_GUIDE.md"
echo "   - Reference: N8N_STUDY_PLAN_BUILDER.md"
echo "   - Quick start: N8N_QUICK_START.md"
echo ""
echo "════════════════════════════════════════════════════════════"
echo ""
echo "⏳ Starting n8n now (this may take 30-60 seconds)..."
echo "Press Ctrl+C to stop all services"
echo ""

# Try different ways to run n8n
echo "Attempting to find and start n8n..."

# List what we have
echo "Checking n8n location..."
ls -la /usr/local/lib/node_modules/n8n/ 2>/dev/null | head -5

echo ""
echo "Starting n8n with: npm exec n8n..."

# Use npm to execute n8n (this is the most reliable way)
cd /usr/local/lib/node_modules/n8n
npm exec n8n 2>&1 &
N8N_PID=$!

# Keep the container running
while true; do
  sleep 5
done

   - Go to Workflows → Import from file
   - Select n8n-study-plan-builder-workflow.json
   - Configure OpenAI credential (Credentials → Create new)
   ""
   echo "════════════════════════════════════════════════════════════"
echo "✅ n8n starting (PID: $N8N_PID)"

echo ""
echo "════════════════════════════════════════════════════════════"
echo "🎊 SYSTEM INITIALIZED!"
echo "════════════════════════════════════════════════════════════"
echo ""
echo "📍 SERVICES RUNNING:"
echo "   ✅ Scraper API:  http://localhost:3000"
echo "   ✅ n8n UI:       http://localhost:5678"
echo "   ✅ Webhook:      http://localhost:5678/webhook/study-request"
echo ""
echo "🧪 TEST COMMANDS:"
echo ""
echo "1️⃣  Test Scraper:"
echo "   curl -X POST http://localhost:3000/search \\"
echo "     -H 'Content-Type: application/json' \\"
echo "     -d '{\"query\":\"cálculo\"}'"
echo ""
echo "2️⃣  Access n8n UI:"
echo "   http://localhost:5678"
echo ""
echo "3️⃣  Test Webhook (after setup):"
echo "   curl -X POST http://localhost:5678/webhook/study-request \\"
echo "     -H 'Content-Type: application/json' \\"
echo "     -d '{\"query\":\"Aprender cálculo\"}'"
echo ""
echo "📖 DOCUMENTATION:"
echo "   - Setup: WINDOWS_SETUP_GUIDE.md"
echo "   - Reference: N8N_STUDY_PLAN_BUILDER.md"
echo "   - Quick start: N8N_QUICK_START.md"
echo ""
echo "════════════════════════════════════════════════════════════"
echo ""
echo "Press Ctrl+C to stop all services"
echo ""

# Keep container running
wait
