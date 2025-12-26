/**
 * Scraper API Server
 * 
 * Exposes the OPAC scraper as a REST API for n8n integration
 * Run: node scraper-api.js
 * 
 * Endpoint: POST /search
 * Body: { "query": "string", "max_pages": number, "debug": boolean }
 * Response: { "query": "...", "results": [...], "status": "success" }
 */

const http = require('http');
const url = require('url');
const { Config, Logger, OpacScraper } = require('./scraper');

const PORT = process.env.API_PORT || 3000;

class ScraperAPI {
  constructor() {
    this.scraper = new OpacScraper();
  }

  async handleSearchRequest(req, res) {
    // Only accept POST requests
    if (req.method !== 'POST') {
      res.writeHead(405, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify({ error: 'Method not allowed. Use POST.' }));
      return;
    }

    // Parse JSON body
    let body = '';
    req.on('data', chunk => {
      body += chunk.toString();
    });

    req.on('end', async () => {
      try {
        const payload = JSON.parse(body);

        // Validate required fields
        if (!payload.query) {
          res.writeHead(400, { 'Content-Type': 'application/json' });
          res.end(JSON.stringify({ error: 'Missing required field: query' }));
          return;
        }

        // Extract parameters
        const searchQuery = payload.query;
        const maxPages = payload.max_pages || 3;
        const debug = payload.debug || false;

        console.log(`[${new Date().toISOString()}] Search request: "${searchQuery}" (max_pages: ${maxPages})`);

        // Create scraper instance with custom config
        const config = new Config();
        config.searchQuery = searchQuery;
        config.maxPages = maxPages;
        
        const logger = new Logger();
        const scraper = new OpacScraper(config, logger);

        // Execute search
        const startTime = Date.now();
        await scraper.scrape();
        const duration = Date.now() - startTime;

        // Format response
        const response = {
          query: searchQuery,
          pages_scraped: scraper.pagesScraped,
          total_results: scraper.results.length,
          status: scraper.results.length > 0 ? 'success' : 'no_results',
          results: scraper.results,
          duration_ms: duration,
          timestamp: new Date().toISOString()
        };

        if (debug) {
          response.debug = {
            execution_time: `${duration}ms`,
            results_per_page: scraper.results.length / scraper.pagesScraped
          };
        }

        // Send response
        res.writeHead(200, { 'Content-Type': 'application/json' });
        res.end(JSON.stringify(response, null, 2));

      } catch (error) {
        console.error(`[ERROR] ${error.message}`);

        const errorResponse = {
          query: '',
          status: 'error',
          error_message: error.message,
          results: [],
          timestamp: new Date().toISOString()
        };

        res.writeHead(500, { 'Content-Type': 'application/json' });
        res.end(JSON.stringify(errorResponse));
      }
    });
  }

  async handleHealthCheck(req, res) {
    res.writeHead(200, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify({
      status: 'healthy',
      service: 'OPAC Univalle Scraper API',
      version: '1.0.0',
      timestamp: new Date().toISOString()
    }));
  }

  start() {
    const server = http.createServer((req, res) => {
      // Set CORS headers
      res.setHeader('Access-Control-Allow-Origin', '*');
      res.setHeader('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
      res.setHeader('Access-Control-Allow-Headers', 'Content-Type');

      // Handle CORS preflight
      if (req.method === 'OPTIONS') {
        res.writeHead(200);
        res.end();
        return;
      }

      const parsedUrl = url.parse(req.url, true);
      const pathname = parsedUrl.pathname;

      // Route requests
      if (pathname === '/search') {
        this.handleSearchRequest(req, res);
      } else if (pathname === '/health') {
        this.handleHealthCheck(req, res);
      } else if (pathname === '/') {
        res.writeHead(200, { 'Content-Type': 'application/json' });
        res.end(JSON.stringify({
          message: 'OPAC Univalle Scraper API',
          endpoints: {
            'POST /search': 'Search for books in OPAC',
            'GET /health': 'Health check',
            'GET /': 'This message'
          },
          example_request: {
            method: 'POST',
            path: '/search',
            body: {
              query: 'cálculo',
              max_pages: 3,
              debug: false
            }
          }
        }, null, 2));
      } else {
        res.writeHead(404, { 'Content-Type': 'application/json' });
        res.end(JSON.stringify({ error: 'Not found' }));
      }
    });

    server.listen(PORT, () => {
      console.log(`🚀 OPAC Scraper API listening on port ${PORT}`);
      console.log(`📖 Health check: http://localhost:${PORT}/health`);
      console.log(`🔍 Search endpoint: POST http://localhost:${PORT}/search`);
      console.log(`📚 Example: curl -X POST http://localhost:${PORT}/search -H "Content-Type: application/json" -d '{"query":"cálculo"}'`);
    });

    // Graceful shutdown
    process.on('SIGTERM', () => {
      console.log('SIGTERM received, shutting down gracefully');
      server.close(() => {
        console.log('Server closed');
        process.exit(0);
      });
    });
  }
}

// Start server
const api = new ScraperAPI();
api.start();

module.exports = ScraperAPI;
