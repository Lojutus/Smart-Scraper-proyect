# Windows Setup Guide - OPAC Scraper + n8n Workflow

Complete step-by-step guide for Windows users (PowerShell).

---

## 📋 Prerequisites

Before starting, ensure you have:

### Required Software
```powershell
# Check if installed:
docker --version           # Should be 4.0+
docker-compose --version   # Should be 2.0+
node --version            # Should be 18+
npm --version             # Should be 9+
```

### Installation (if needed)
1. **Docker Desktop:** https://www.docker.com/products/docker-desktop
   - Includes Docker & Docker Compose
   - Requires Windows 10/11 Pro/Enterprise
   - Enable WSL 2 backend

2. **Node.js:** https://nodejs.org/ (LTS version)
   - npm comes with Node.js

3. **PowerShell:** Windows 10/11 (built-in)
   - Or Windows Terminal from Microsoft Store

4. **Visual Studio Code:** https://code.visualstudio.com/ (optional, recommended)

---

## 🚀 Step 1: Prepare Project

### 1.1 Open PowerShell
```powershell
# As Administrator (right-click → Run as administrator)
```

### 1.2 Navigate to Project
```powershell
cd "C:\Users\YourName\Desktop\n8n\opac-scraper"
# or wherever you saved it
```

### 1.3 Verify Files
```powershell
# Should see:
dir

# Look for:
# - Dockerfile
# - docker-compose.yml
# - scraper-api.js
# - n8n-study-plan-builder-workflow.json
# - package.json
```

---

## 🐳 Step 2: Build Docker Image

### 2.1 Build Scraper Image
```powershell
docker build -t opac-univalle-scraper .
```

**Expected Output:**
```
[1/9] FROM node:18-bookworm
[2/9] WORKDIR /app
...
[9/9] RUN npm install --production
Successfully built abc123...
```

### 2.2 Verify Build (Optional)
```powershell
docker images | Select-String opac-univalle-scraper
```

**Expected Output:**
```
opac-univalle-scraper  latest  abc123...  2 minutes ago  800MB
```

---

## 📦 Step 3: Install Dependencies

### 3.1 Install Node Packages
```powershell
npm install
```

**Expected Output:**
```
added 45 packages in 2.3s
```

### 3.2 Install Python (Optional, for test scripts)
```powershell
# Download from https://www.python.org/downloads/
python --version  # Should be 3.8+
```

---

## 🔧 Step 4: Configure Environment

### 4.1 Create .env File
```powershell
# Copy example
Copy-Item ".env.example" ".env"

# Or create manually:
# In PowerShell
New-Item -Path ".env" -ItemType File
```

### 4.2 Edit .env File
```powershell
# Open in Notepad
notepad .env
```

**Add/Update these variables:**
```env
# Scraper Settings
TIMEZONE=America/Bogota
HEADLESS=true
MAX_PAGES=3
SEARCH_QUERY=cálculo
DEBUG=false
NODE_ENV=production

# Scraper API
SCRAPER_MODE=api
PORT=3000

# n8n Settings (optional, for local testing)
N8N_PORT=5678
OPENAI_API_KEY=sk-your-key-here
SCRAPER_URL=http://scraper:3000
```

### 4.3 Save & Close
- Press Ctrl+S to save
- Close Notepad

---

## 🎯 Step 5: Start Services

### 5.1 Start All Services
```powershell
docker-compose up -d
```

**Expected Output:**
```
[+] Running 2/2
 ✓ Container scraper     Started
 ✓ Container n8n        Started
```

### 5.2 Check Status
```powershell
docker-compose ps

# Or
docker ps
```

**Expected Output:**
```
CONTAINER ID  IMAGE  STATUS          PORTS
abc123...     node   Up 2 minutes     0.0.0.0:3000->3000/tcp
def456...     n8n    Up 2 minutes     0.0.0.0:5678->5678/tcp
```

### 5.3 View Logs (Optional)
```powershell
# All logs
docker-compose logs

# Follow scraper
docker-compose logs -f scraper

# Follow n8n
docker-compose logs -f n8n

# Stop following: Ctrl+C
```

---

## 🧪 Step 6: Test Scraper

### 6.1 Health Check
```powershell
curl.exe -i http://localhost:3000/health

# Or using PowerShell:
Invoke-WebRequest -Uri "http://localhost:3000/health" -UseBasicParsing | ConvertTo-Json
```

**Expected Output:**
```
HTTP/1.1 200 OK
{"status":"healthy","timestamp":"2025-12-24T..."}
```

### 6.2 Search Library
```powershell
curl.exe -X POST http://localhost:3000/search `
  -H "Content-Type: application/json" `
  -d '{"query":"cálculo"}'
```

**Or using PowerShell:**
```powershell
$body = @{
    query = "cálculo"
    max_pages = 2
} | ConvertTo-Json

Invoke-WebRequest -Uri "http://localhost:3000/search" `
  -Method POST `
  -Headers @{"Content-Type"="application/json"} `
  -Body $body | ConvertFrom-Json | ConvertTo-Json
```

**Expected Output:**
```json
{
  "status": "success",
  "query": "cálculo",
  "total_results": 10,
  "results": [
    {
      "title": "Cálculo...",
      "authors": ["..."],
      "isbn": "...",
      "copies": 3
    }
  ]
}
```

---

## 🔌 Step 7: Access n8n Web Interface

### 7.1 Open Browser
- URL: `http://localhost:5678`
- Opens in: Edge, Chrome, Firefox (any modern browser)

### 7.2 Create Account
- Username: Your name
- Email: Your email
- Password: Strong password
- Click "Get started"

### 7.3 Import Workflow
1. Click "Workflows" (left menu)
2. Click "Import from file"
3. Select: `n8n-study-plan-builder-workflow.json`
4. Click "Import"

**Expected:** Workflow appears in list with 17 nodes

---

## 🔐 Step 8: Configure OpenAI

### 8.1 Get API Key
1. Go to: https://platform.openai.com/api/account/api-keys
2. Click "Create new secret key"
3. Copy the key (shows only once!)
4. Keep it safe (don't commit to Git!)

### 8.2 Add to n8n
1. In n8n UI, click "Credentials" (left menu)
2. Click "Create new credential"
3. Type "OpenAI" and select
4. Paste your API key
5. Click "Save"

### 8.3 Update Workflow
1. Open the imported workflow
2. Click on "AI" nodes (nodes 4 and 12)
3. Click "Change" in credential selector
4. Select your OpenAI credential
5. Save workflow (Ctrl+S)

---

## 📝 Step 9: Test Workflow

### 9.1 Start Manual Test
In n8n UI:
1. Find your workflow
2. Click "Test workflow"
3. Click the blue play button

### 9.2 Send Test Request
```powershell
curl.exe -X POST http://localhost:5678/webhook/study-request `
  -H "Content-Type: application/json" `
  -d '{"query":"Aprender cálculo","preferences":{"max_books":3,"weeks":8}}'
```

**Or using PowerShell:**
```powershell
$body = @{
    query = "Aprender cálculo"
    preferences = @{
        max_books = 3
        weeks = 8
    }
} | ConvertTo-Json

Invoke-WebRequest -Uri "http://localhost:5678/webhook/study-request" `
  -Method POST `
  -Headers @{"Content-Type"="application/json"} `
  -Body $body
```

### 9.3 Monitor Execution
1. In n8n UI, click "Executions"
2. See your test execution
3. Click it to view details
4. Check "Output" tab for results
5. Check "Logs" tab for any errors

---

## 📊 Step 10: View Results

### 10.1 Check Generated Files
```powershell
# List files in current directory
dir *.json

# View latest study plan
Get-ChildItem -Path "study-plans" -File | Sort-Object -Property LastWriteTime -Descending | Select-Object -First 1
```

### 10.2 View Plan Content
```powershell
# Open latest plan in Notepad
notepad (Get-ChildItem "study-plans\*.json" | Sort-Object LastWriteTime -Descending | Select-Object -First 1).FullName

# Or view in PowerShell
Get-Content (Get-ChildItem "study-plans\*.json" | Sort-Object LastWriteTime -Descending | Select-Object -First 1).FullName | ConvertFrom-Json | ConvertTo-Json
```

---

## 🔍 Troubleshooting Windows

### Issue: "Docker command not found"
**Solution:** 
1. Restart PowerShell (or restart Windows)
2. Verify installation: `docker --version`
3. Check Docker Desktop is running (system tray)

### Issue: "Port 3000/5678 already in use"
**Solution:**
```powershell
# Find process using port 3000
netstat -ano | Select-String ":3000"

# Kill process
taskkill /PID <PID> /F

# Or use different port in docker-compose.yml
```

### Issue: "Permission denied"
**Solution:**
1. Run PowerShell as Administrator
2. Check file permissions: `icacls .env`
3. Give full access: `icacls .env /grant:r "$env:USERNAME:F"`

### Issue: "Out of memory"
**Solution:**
1. Stop containers: `docker-compose down`
2. Docker → Preferences → Resources
3. Increase RAM to 4GB+
4. Restart: `docker-compose up -d`

### Issue: "WSL 2 installation incomplete"
**Solution:**
1. Install WSL 2: `wsl --install`
2. Restart Windows
3. Download Linux kernel: https://aka.ms/wsl2kernel
4. Set default WSL: `wsl --set-default-version 2`

### Issue: "Curl not recognized"
**Solution:**
```powershell
# Use PowerShell Invoke-WebRequest instead:
Invoke-WebRequest -Uri "http://localhost:3000/health" -UseBasicParsing

# Or install curl:
# choco install curl (if using Chocolatey)
```

---

## 📱 Common PowerShell Commands

```powershell
# Navigation
cd "C:\path\to\project"
pwd                                    # Current directory
ls / dir                              # List files
mkdir folder-name                     # Create directory

# Docker
docker ps                             # Running containers
docker logs container-name            # View logs
docker exec -it container-name bash   # Enter container
docker-compose up -d                  # Start services
docker-compose down                   # Stop services
docker-compose logs -f                # Follow logs

# Networking
netstat -ano | Select-String ":3000" # Check port
Test-NetConnection -ComputerName localhost -Port 3000  # Test connection

# Files
Copy-Item source.txt dest.txt        # Copy file
Remove-Item file.txt                 # Delete file
Get-Content file.txt                 # View file
New-Item -Path file.txt -ItemType File  # Create file

# Web Requests
Invoke-WebRequest -Uri url -UseBasicParsing
Invoke-RestMethod -Uri url -Method POST -Body json

# Process Management
Get-Process                           # Running processes
Stop-Process -Name process-name       # Kill process
taskkill /PID <PID> /F              # Force kill
```

---

## 🎯 Windows Shortcuts

```
Ctrl+C          - Stop running command
Ctrl+V          - Paste (in PowerShell)
Shift+Right     - Select text
Tab             - Auto-complete path
Alt+F4          - Close window
Win+V           - Clipboard history
Win+Shift+S     - Screenshot
```

---

## 📍 Important Paths on Windows

```
Program Files: C:\Program Files
Docker:       C:\Program Files\Docker
AppData:      C:\Users\YourName\AppData
Documents:    C:\Users\YourName\Documents
Desktop:      C:\Users\YourName\Desktop
Project:      C:\Users\YourName\Desktop\n8n\opac-scraper
```

---

## 🔄 Restart Services

### Quick Restart
```powershell
docker-compose restart
```

### Full Restart
```powershell
# Stop all
docker-compose down

# Wait 2 seconds
Start-Sleep -Seconds 2

# Start all
docker-compose up -d

# Verify
docker-compose ps
```

---

## 🧹 Cleanup Commands

### Free Up Space
```powershell
# Remove stopped containers
docker container prune -f

# Remove unused images
docker image prune -a -f

# Remove unused volumes
docker volume prune -f

# Total cleanup (WARNING!)
docker system prune -a -f --volumes
```

### Delete Old Logs
```powershell
# Clear Docker logs
$containers = docker ps -aq
foreach ($container in $containers) {
    docker logs $container > $null
}

# Or delete files directly
Remove-Item -Path "./logs/*" -Force
```

---

## 📚 Documentation Files to Read

In order:

1. **QUICK_REFERENCE.md** (2 min)
   - One-page cheat sheet
   - Common commands

2. **N8N_QUICK_START.md** (5 min)
   - Fast setup overview
   - Key steps only

3. **N8N_README.md** (10 min)
   - What it does
   - Architecture overview

4. **N8N_STUDY_PLAN_BUILDER.md** (30 min)
   - Complete node explanation
   - Advanced configuration

5. **N8N_CONFIGURATION_GUIDE.md** (30 min)
   - Production setup
   - All options explained

6. **N8N_TEST_CASES.md** (20 min)
   - Testing scenarios
   - Example payloads
   - Troubleshooting

---

## ✅ Windows Verification Checklist

- [ ] Docker installed and running
- [ ] Project folder accessible
- [ ] .env file created with credentials
- [ ] Docker image built successfully
- [ ] docker-compose up -d works
- [ ] Scraper health check returns 200
- [ ] Scraper search returns results
- [ ] n8n accessible at localhost:5678
- [ ] Workflow imported to n8n
- [ ] OpenAI credential configured
- [ ] Test execution runs successfully
- [ ] Study plan file created

---

## 🆘 Getting Help

### Check Logs
```powershell
# All logs
docker-compose logs --tail=50

# Just errors
docker-compose logs | Select-String -Pattern "ERROR|error|Error"

# Real-time
docker-compose logs -f
```

### Test Components Separately
```powershell
# Test just scraper
docker run --rm opac-univalle-scraper

# Test just scraper API
docker run -d -p 3000:3000 opac-univalle-scraper

# Test just n8n
docker run -d -p 5678:5678 -e N8N_ENCRYPTION_KEY=test n8n/n8n
```

### Check Resources
```powershell
# View container stats
docker stats

# Check disk space
Get-PSDrive C

# Check memory
Get-WmiObject Win32_OperatingSystem | Select-Object -Property @{n='MemoryUsageGB';e={[math]::round(($_.TotalVisibleMemorySize - $_.FreePhysicalMemory) / 1MB / 1024, 2)}}
```

---

## 🎓 Learning Resources

- **Docker Docs:** https://docs.docker.com/
- **n8n Docs:** https://docs.n8n.io/
- **PowerShell Docs:** https://docs.microsoft.com/powershell/
- **OpenAI API:** https://platform.openai.com/docs/

---

## 🎯 Next Steps After Setup

1. Read [N8N_QUICK_START.md](N8N_QUICK_START.md) for 5-minute overview
2. Complete [Step 5-9 above](#-step-5-start-services) if not done
3. Test with different queries (not just "cálculo")
4. Customize AI prompts in n8n
5. Set up monitoring (docker stats, logs)
6. Plan for production deployment

---

## 💾 Important Reminders

✅ **DO:**
- Keep `.env` file safe (don't commit to Git!)
- Backup workflow regularly: `Copy-Item n8n-study-plan-builder-workflow.json n8n-study-plan-builder-workflow.backup.json`
- Monitor Docker resources: `docker stats`
- Check logs regularly: `docker-compose logs`
- Update credentials when they change

❌ **DON'T:**
- Share API keys via email or chat
- Delete `.env` file (keep as backup)
- Run with `--privileged` flag unless necessary
- Use `rm -rf` without backups first
- Ignore error messages in logs

---

**Windows Setup Guide Version:** 1.0  
**Created:** 2025-12-24  
**Status:** ✅ Complete  
**Tested on:** Windows 10/11 with Docker Desktop

**You're all set!** 🚀
