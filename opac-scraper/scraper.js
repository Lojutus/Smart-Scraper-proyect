#!/usr/bin/env node

const { chromium } = require('playwright');
const axios = require('axios');
const fs = require('fs');
const path = require('path');

// ==================== CONFIGURATION ====================

class Config {
  constructor() {
    this.searchQuery = process.env.SEARCH_QUERY || '';
    this.outputPath = process.env.OUTPUT_PATH || '/data/results.json';
    this.n8nWebhookUrl = process.env.N8N_WEBHOOK_URL || '';
    this.maxPages = parseInt(process.env.MAX_PAGES || '3', 10);
    this.headless = (process.env.HEADLESS || 'true').toLowerCase() === 'true';
    this.timezone = process.env.TIMEZONE || 'America/Bogota';
    this.userAgent = process.env.USER_AGENT || 
      'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36';
    this.navigationTimeout = parseInt(process.env.NAVIGATION_TIMEOUT || '30000', 10);
    this.waitForSelectorTimeout = parseInt(process.env.WAIT_SELECTOR_TIMEOUT || '20000', 10);
    this.rateLimitMs = parseInt(process.env.RATE_LIMIT_MS || '1500', 10);
  }

  validate() {
    if (!this.searchQuery) {
      throw new Error('SEARCH_QUERY environment variable is required');
    }
  }
}

// ==================== LOGGER ====================

class Logger {
  constructor(logPath = '/data/scrape.log') {
    this.logPath = logPath;
    this.logs = [];
  }

  log(level, message, data = {}) {
    const timestamp = new Date().toISOString();
    const logEntry = {
      timestamp,
      level,
      message,
      ...data
    };
    this.logs.push(logEntry);
    
    const output = `[${timestamp}] [${level}] ${message}`;
    console.log(output);
    if (data && Object.keys(data).length > 0) {
      console.log(JSON.stringify(data, null, 2));
    }
  }

  info(message, data) {
    this.log('INFO', message, data);
  }

  error(message, data) {
    this.log('ERROR', message, data);
  }

  debug(message, data) {
    this.log('DEBUG', message, data);
  }

  warn(message, data) {
    this.log('WARN', message, data);
  }

  save() {
    try {
      const dir = path.dirname(this.logPath);
      if (!fs.existsSync(dir)) {
        fs.mkdirSync(dir, { recursive: true });
      }
      fs.writeFileSync(this.logPath, JSON.stringify(this.logs, null, 2), 'utf-8');
    } catch (err) {
      console.error('Failed to save logs:', err.message);
    }
  }
}

// ==================== SCRAPER ====================

class OpacScraper {
  constructor(config, logger) {
    this.config = config;
    this.logger = logger;
    this.baseUrl = 'https://opac.univalle.edu.co/cgi-olib/';
    this.browser = null;
    this.page = null;
    this.results = [];
    this.pagesScraped = 0;
  }

  async sleep(ms) {
    return new Promise(resolve => setTimeout(resolve, ms));
  }

  async initialize() {
    this.logger.info('Initializing Playwright browser', {
      headless: this.config.headless,
      userAgent: this.config.userAgent
    });

    try {
      this.browser = await chromium.launch({
        headless: this.config.headless,
        args: ['--disable-blink-features=AutomationControlled']
      });

      this.page = await this.browser.newPage({
        userAgent: this.config.userAgent,
        timezoneId: this.config.timezone
      });

      this.page.setDefaultTimeout(this.config.navigationTimeout);
      this.page.setDefaultNavigationTimeout(this.config.navigationTimeout);

      this.logger.info('Browser initialized successfully');
    } catch (err) {
      this.logger.error('Failed to initialize browser', { error: err.message });
      throw err;
    }
  }

  async loadBase() {
    this.logger.info('Loading OPAC base URL', { url: this.baseUrl });

    try {
      const startTime = Date.now();
      await this.page.goto(this.baseUrl, { waitUntil: 'networkidle' });
      const duration = Date.now() - startTime;

      this.logger.info('Base URL loaded', { duration_ms: duration });

      // Wait for the search input field to be available in the DOM
      try {
        await this.page.waitForSelector('#searchInputField1', {
          timeout: 20000
        });
        this.logger.info('Search input field found and ready');
      } catch (err) {
        this.logger.warn('Could not find search input with waitForSelector, trying alternative approach');
        
        // Try waiting for the input by checking the DOM directly
        await this.page.waitForFunction(
          () => {
            const input = document.getElementById('searchInputField1');
            return input !== null && input.offsetParent !== null; // offsetParent null means hidden
          },
          { timeout: 20000 }
        );
        this.logger.info('Search input found via DOM check');
      }

      // Also wait for gnoSearch function to be available
      await this.page.waitForFunction(
        () => typeof window.gnoSearch === 'function',
        { timeout: 20000 }
      );

      this.logger.info('OPAC page fully loaded and ready for search');
      await this.sleep(1000); // Give it a moment to finish all rendering
    } catch (err) {
      this.logger.error('Failed to load base URL', { error: err.message });
      throw err;
    }
  }

  async performSearch() {
    this.logger.info('Performing search', { query: this.config.searchQuery });

    try {
      // Fill the search input directly - we already verified it exists in loadBase()
      const inputSelector = '#searchInputField1';
      
      try {
        await this.page.fill(inputSelector, this.config.searchQuery);
        this.logger.info('Search input filled successfully', { query: this.config.searchQuery });
      } catch (err) {
        this.logger.error('Failed to fill search input', { error: err.message });
        throw err;
      }

      await this.sleep(500); // Brief pause

      // Click the search button
      const buttonSelector = '#searchFormButton';
      try {
        await this.page.click(buttonSelector);
        this.logger.info('Search button clicked');
      } catch (err) {
        this.logger.warn('Could not click button, trying form submission', { error: err.message });
        // Try using gnoSearch function
        try {
          await this.page.evaluate(() => {
            if (typeof window.gnoSearch === 'function') {
              window.gnoSearch();
            }
          });
          this.logger.info('Search executed via gnoSearch function');
        } catch (e) {
          this.logger.error('Failed to execute search', { error: e.message });
          throw e;
        }
      }

      // Wait for results to load
      this.logger.info('Waiting for search results');
      await this.sleep(3000); // Wait 3 seconds for AJAX to complete
      
      try {
        // Try multiple result selectors
        const resultSelectors = [
          'td.hitlist_ticol',
          'div.hitlist',
          'table.hitlist tbody tr',
          'div.results',
          'li.result'
        ];

        let resultFound = false;
        for (const selector of resultSelectors) {
          try {
            await this.page.waitForSelector(selector, { timeout: 5000 });
            this.logger.info('Search results found', { selector });
            resultFound = true;
            break;
          } catch (err) {
            // Try next selector
          }
        }

        if (!resultFound) {
          this.logger.warn('No results found with any selector');
          // Save page for debugging
          try {
            const pageContent = await this.page.content();
            fs.writeFileSync('/data/search_no_results.html', pageContent, 'utf-8');
            this.logger.debug('Saved no-results page for debugging');
          } catch (e) {
            // Ignore save errors
          }
        }
      } catch (err) {
        this.logger.warn('Error waiting for results', { error: err.message });
      }

    } catch (err) {
      this.logger.error('Search failed', { error: err.message });
      throw err;
    }
  }

  extractYear(text) {
    const yearMatch = text.match(/\b(19|20)\d{2}\b/);
    return yearMatch ? yearMatch[0] : null;
  }

  extractISBN(text) {
    const isbnMatch = text.match(/ISBN:\s*([\d\-Xx]+)/i);
    return isbnMatch ? isbnMatch[1].trim() : null;
  }

  extractCopies(text) {
    const copiesMatch = text.match(/Ejemplares:\s*(\d+)/i);
    return copiesMatch ? parseInt(copiesMatch[1], 10) : null;
  }

  async extractResults() {
    this.logger.info('Extracting results from page');

    try {
      // Save page HTML for debugging
      const pageHtml = await this.page.content();
      const debugFile = '/data/search_result.html';
      try {
        fs.writeFileSync(debugFile, pageHtml, 'utf-8');
        this.logger.debug('Saved search result HTML for debugging', { path: debugFile });
      } catch (err) {
        this.logger.debug('Could not save HTML debug', { error: err.message });
      }

      const results = await this.page.evaluate(() => {
        const items = [];
        
        // Try multiple selectors for result containers
        let hitlistElements = document.querySelectorAll('td.hitlist_ticol');
        if (hitlistElements.length === 0) {
          hitlistElements = document.querySelectorAll('div.hitlist');
        }
        if (hitlistElements.length === 0) {
          hitlistElements = document.querySelectorAll('tr.hitlist');
        }
        if (hitlistElements.length === 0) {
          hitlistElements = document.querySelectorAll('li.result');
        }

        hitlistElements.forEach((td) => {
          try {
            // Extract title
            const titleElement = td.querySelector('a');
            const title = titleElement ? titleElement.innerText.trim() : '';

            // Extract full text for parsing
            const fullText = td.innerText;

            // Extract authors from span.extras > i
            const authorsElements = td.querySelectorAll('.extras i');
            const authors = Array.from(authorsElements)
              .map(el => el.innerText.trim())
              .filter(text => text.length > 0)
              .join('; ');

            // Extract type from span.tihitlist_l3 if exists
            const typeElement = td.querySelector('.tihitlist_l3');
            const type = typeElement ? typeElement.innerText.trim() : '';

            // Store raw HTML for debugging
            const rawHtml = td.outerHTML;

            items.push({
              title,
              authors,
              type,
              fullText,
              rawHtml
            });
          } catch (err) {
            console.error('Error extracting item:', err.message);
          }
        });

        return items;
      });

      this.logger.debug('Extracted raw results', { count: results.length });

      // Process results with additional parsing
      const processedResults = results.map(item => {
        const year = this.extractYear(item.fullText);
        const isbn = this.extractISBN(item.fullText);
        const copies = this.extractCopies(item.fullText);

        return {
          title: item.title,
          authors: item.authors,
          year: year,
          isbn: isbn,
          type: item.type,
          copies: copies,
          raw_html: item.rawHtml
        };
      });

      this.results.push(...processedResults);
      this.logger.info('Results extracted', { count: processedResults.length });

      return processedResults.length;
    } catch (err) {
      this.logger.error('Failed to extract results', { error: err.message });
      return 0;
    }
  }

  async handlePagination() {
    this.logger.info('Checking for pagination', { currentPage: this.pagesScraped });

    try {
      // Look for next page button
      const nextPageSelectors = [
        'a.next',
        'a:has-text("Next")',
        'a:has-text("Siguiente")',
        'button.next-page',
        'a[rel="next"]'
      ];

      let nextPageFound = false;
      for (const selector of nextPageSelectors) {
        try {
          const element = await this.page.$(selector);
          if (element && !element.isDisabled?.()) {
            this.logger.debug('Found next page button', { selector });
            await element.click();
            nextPageFound = true;
            break;
          }
        } catch (err) {
          // Continue
        }
      }

      if (nextPageFound) {
        await this.sleep(this.config.rateLimitMs);
        try {
          await this.page.waitForSelector('td.hitlist_ticol', {
            timeout: this.config.waitForSelectorTimeout
          });
          return true;
        } catch (err) {
          this.logger.warn('Timeout waiting for next page results');
          return false;
        }
      }

      return false;
    } catch (err) {
      this.logger.warn('Pagination check failed', { error: err.message });
      return false;
    }
  }

  async scrape() {
    this.logger.info('Starting scrape operation', {
      query: this.config.searchQuery,
      maxPages: this.config.maxPages
    });

    const startTime = Date.now();

    try {
      await this.initialize();
      await this.loadBase();
      await this.performSearch();

      // First page
      this.pagesScraped = 1;
      const firstPageCount = await this.extractResults();

      if (firstPageCount === 0) {
        this.logger.info('No results found', { query: this.config.searchQuery });
      } else {
        // Handle pagination
        while (this.pagesScraped < this.config.maxPages) {
          const hasNext = await this.handlePagination();
          if (!hasNext) {
            this.logger.info('No more pages available');
            break;
          }

          this.pagesScraped++;
          const pageCount = await this.extractResults();

          if (pageCount === 0) {
            this.logger.info('No results on this page, stopping pagination');
            break;
          }
        }
      }

      const duration = Date.now() - startTime;
      this.logger.info('Scrape completed', {
        pages: this.pagesScraped,
        results: this.results.length,
        duration_ms: duration
      });

      return this.buildOutput();
    } catch (err) {
      this.logger.error('Scrape failed', { error: err.message, stack: err.stack });
      return this.buildErrorOutput(err.message);
    } finally {
      if (this.browser) {
        await this.browser.close();
        this.logger.info('Browser closed');
      }
      this.logger.save();
    }
  }

  buildOutput() {
    const output = {
      query: this.config.searchQuery,
      timestamp: new Date().toISOString(),
      pages_scraped: this.pagesScraped,
      total_results: this.results.length,
      status: this.results.length > 0 ? 'success' : 'no_results',
      results: this.results
    };

    return output;
  }

  buildErrorOutput(errorMessage) {
    return {
      query: this.config.searchQuery,
      timestamp: new Date().toISOString(),
      pages_scraped: this.pagesScraped,
      total_results: 0,
      status: 'error',
      error_message: errorMessage,
      results: []
    };
  }

  async saveResults(output) {
    try {
      const dir = path.dirname(this.config.outputPath);
      if (!fs.existsSync(dir)) {
        fs.mkdirSync(dir, { recursive: true });
      }

      fs.writeFileSync(
        this.config.outputPath,
        JSON.stringify(output, null, 2),
        'utf-8'
      );

      this.logger.info('Results saved to file', { path: this.config.outputPath });
    } catch (err) {
      this.logger.error('Failed to save results', { error: err.message });
      throw err;
    }
  }

  async postToWebhook(output) {
    if (!this.config.n8nWebhookUrl) {
      this.logger.debug('No webhook URL configured, skipping POST');
      return;
    }

    try {
      this.logger.info('POSTing results to webhook', { url: this.config.n8nWebhookUrl });

      const response = await axios.post(this.config.n8nWebhookUrl, output, {
        timeout: 10000,
        headers: {
          'Content-Type': 'application/json',
          'User-Agent': this.config.userAgent
        }
      });

      this.logger.info('Webhook POST successful', {
        status: response.status,
        statusText: response.statusText
      });
    } catch (err) {
      this.logger.error('Failed to POST to webhook', {
        error: err.message,
        status: err.response?.status
      });
      throw err;
    }
  }
}

// ==================== MAIN ====================

async function main() {
  const config = new Config();
  const logger = new Logger();

  try {
    config.validate();
    logger.info('Configuration loaded', {
      searchQuery: config.searchQuery,
      maxPages: config.maxPages,
      headless: config.headless
    });

    const scraper = new OpacScraper(config, logger);
    const output = await scraper.scrape();

    await scraper.saveResults(output);

    try {
      await scraper.postToWebhook(output);
    } catch (err) {
      // Log but don't fail on webhook error
      logger.error('Webhook failed, but continuing');
    }

    console.log('\n=== FINAL RESULT ===');
    console.log(JSON.stringify(output, null, 2));

    if (output.status !== 'success') {
      process.exit(1);
    }
  } catch (err) {
    logger.error('Fatal error', { error: err.message });
    logger.save();
    console.error(err);
    process.exit(1);
  }
}

if (require.main === module) {
  main();
}

module.exports = { OpacScraper, Config, Logger };
