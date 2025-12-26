# Dockerfile for OPAC Univalle Scraper
# Uses the official Playwright Docker image which includes Node.js and browsers
# See: https://playwright.dev/docs/docker

FROM mcr.microsoft.com/playwright:v1.57.0-jammy

# Set working directory
WORKDIR /app

# Create data directory for outputs
RUN mkdir -p /data && chmod 777 /data

# Copy package files
COPY package*.json ./

# Install Node dependencies
# Note: browsers are already installed in this base image
RUN npm install --production

# Copy application files
COPY scraper.js scraper-api.js ./

# Set environment variables with defaults
ENV NODE_ENV=production \
    PORT=3000 \
    HEADLESS=true \
    TIMEZONE=America/Bogota \
    MAX_PAGES=3 \
    RATE_LIMIT_MS=1500 \
    NAVIGATION_TIMEOUT=30000 \
    WAIT_SELECTOR_TIMEOUT=20000

# Create data directory and non-root user for security
# The official image already has a 'pwuser' but we can stick to 'scraper' or just use 'pwuser'
# To minimize disruption to permissions logic, we'll create 'scraper' as before
RUN mkdir -p /data && \
    useradd -m -u 1001 scraper && \
    chown -R scraper:scraper /app /data

USER scraper

# Expose API port
EXPOSE 3000

# Default command starts the API server
CMD ["node", "scraper-api.js"]

