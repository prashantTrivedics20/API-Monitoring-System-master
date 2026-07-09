# 🧪 How to Test API Monitoring System

## 📦 What You Got

I've created a **complete testing suite** for your API Monitoring System:

### 📄 Files Created

1. **API-Monitoring-System.postman_collection.json** - Postman collection with all endpoints
2. **API-Monitoring-System.postman_environment.json** - Postman environment variables
3. **test-api.ps1** - Automated PowerShell test script
4. **TESTING_GUIDE.md** - Detailed testing guide with troubleshooting
5. **QUICK_REFERENCE.md** - Quick reference card for all endpoints
6. **sample-data/** folder - 9 JSON files with sample request bodies

---

## 🚀 Quick Start (3 Steps)

### Step 1: Start Docker Services
```powershell
cd "c:\Users\Prashant trivedi\Downloads\API-Monitoring-System-master\server"
docker-compose up -d postgres mongo rabbitmq
```

**Check if running:**
```powershell
docker-compose ps
```
✅ All should show "Up (healthy)"

### Step 2: Start Node.js Server
```powershell
# In the same server directory
npm install  # First time only
npm start
```

✅ You should see:
- ✅ MongoDB connected
- ✅ PG connected successfully
- ✅ RabbitMQ connected
- ✅ Server started on port 3000

### Step 3: Test with Automated Script
```powershell
cd ..
.\test-api.ps1
```

✅ This will run 13 automated tests and show you results!

---

## 📱 Testing with Postman

### Import Files

1. Open Postman
2. Click **Import** button
3. Drag and drop these 2 files:
   - `API-Monitoring-System.postman_collection.json`
   - `API-Monitoring-System.postman_environment.json`

### Set Environment

1. In Postman, top-right corner, select: **"API Monitoring - Local Development"**

### Run Tests in Order

**Just click "Send" for each request in order:**

#### 1️⃣ **Health Check** folder
- Health Check
- Root Endpoint

#### 2️⃣ **Authentication** folder
- **1. Onboard Super Admin** ← Start here (first time only)
  - Token auto-saves to `{{jwt_token}}`
- **2. Login** ← Use this for subsequent sessions
  - Token auto-saves to `{{jwt_token}}`
- 3. Register New User
- 4. Get Profile
- 5. Logout

#### 3️⃣ **Client Management** folder
- **1. Onboard New Client**
  - Client ID auto-saves to `{{client_id}}`
- 2. Create Client User
- **3. Create API Key for Client**
  - API key auto-saves to `{{api_key}}`
- 4. Get All API Keys

#### 4️⃣ **API Hit Ingestion** folder
- Ingest API Hit (generic)
- Ingest API Hit - Success
- Ingest API Hit - Error
- Ingest API Hit - POST Request

Send multiple hits to generate data!

#### 5️⃣ **Analytics** folder
- Get Stats
- Get Dashboard Data
- Get Dashboard - Last 7 Days
- Get Dashboard - Last 30 Days

---

## 🎯 Testing Scenarios

### Scenario 1: Fresh Setup (First Time)
```
1. Start Docker services
2. Start Node server
3. Postman: Onboard Super Admin
4. Postman: Create Client
5. Postman: Create API Key
6. Postman: Send 10+ API hits
7. Postman: View Analytics
```

### Scenario 2: Already Setup (Server Restart)
```
1. Start Docker services
2. Start Node server
3. Postman: Login
4. Postman: Send API hits
5. Postman: View Analytics
```

### Scenario 3: Automated Testing
```powershell
# Just run this script
.\test-api.ps1
```

---

## 📊 What Data to Expect

### After sending 10 API hits, you should see:

**Dashboard Response:**
```json
{
  "success": true,
  "data": {
    "totalHits": 10,
    "avgLatency": 245.6,
    "successRate": 80.0,
    "errorRate": 20.0,
    "endpoints": [
      {
        "endpoint": "/api/v1/users",
        "hitCount": 5,
        "avgLatency": 150.2
      }
    ],
    "statusCodeDistribution": {
      "200": 6,
      "201": 2,
      "500": 2
    }
  }
}
```

---

## 🔍 Verify in Database

### Check MongoDB (Raw Hits)
```bash
docker exec -it api-monitoring-mongo mongosh
use api_monitoring
db.apihits.count()        # Should show hit count
db.apihits.find().limit(5)  # View recent hits
```

### Check PostgreSQL (Analytics)
```bash
docker exec -it api-monitoring-postgres psql -U postgres -d api_monitoring
SELECT * FROM endpoint_metrics LIMIT 5;
```

### Check RabbitMQ (Message Queue)
Browser: http://localhost:15672
- Username: `api_user`
- Password: `secure_password`
- Check "Queues" tab for `api_hits` queue

---

## 🐛 Common Issues & Solutions

### ❌ "password authentication failed for user postgres"
**Solution:**
```bash
# Make sure .env is in correct location
ls server/.env  # Should exist here, NOT in server/src/

# Restart server
npm start
```

### ❌ "Connection refused" or "ECONNREFUSED"
**Solution:**
```bash
# Check if Docker services are running
docker-compose ps

# If not, start them
docker-compose up -d postgres mongo rabbitmq
```

### ❌ "Invalid API Key"
**Solutions:**
1. Use default key: `test_key_123` (in .env VALID_API_KEYS)
2. Or create new key via Postman: Client Management → Create API Key

### ❌ "Unauthorized" error
**Solution:**
1. Login first via Postman
2. Token should auto-save to `{{jwt_token}}`
3. If not, copy token from login response and set manually

### ❌ "Super Admin already exists"
**Solution:**
- Use "Login" endpoint instead of "Onboard Super Admin"
- Onboard is only for first-time setup

---

## 📈 Performance Testing

### Send 100 hits quickly:
```powershell
# PowerShell
1..100 | ForEach-Object {
  Invoke-RestMethod -Uri "http://localhost:3000/api/hit" `
    -Method POST `
    -Headers @{"x-api-key"="test_key_123"} `
    -ContentType "application/json" `
    -Body '{"endpoint":"/test","method":"GET","statusCode":200,"latency":100,"timestamp":"'+(Get-Date -Format 'yyyy-MM-ddTHH:mm:ssZ')+'"}'
  Write-Host "Hit $_/100"
}
```

---

## 🎓 Understanding the Flow

```
┌─────────────────┐
│  Super Admin    │  ← Creates/manages clients
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│     Client      │  ← Company/Organization
└────────┬────────┘
         │
         ├──► Users (Client Users)
         │
         └──► API Keys (for tracking)
                │
                ▼
         ┌──────────────┐
         │  API Hits    │  ← Usage data
         └──────────────┘
                │
                ▼
         ┌──────────────┐
         │  Analytics   │  ← Dashboard
         └──────────────┘
```

---

## ✅ Success Checklist

Before considering testing complete, verify:

- [ ] Docker services running (postgres, mongo, rabbitmq)
- [ ] Server started without errors
- [ ] Super Admin created (or can login)
- [ ] At least 1 client created
- [ ] At least 1 API key generated
- [ ] Successfully sent 10+ API hits
- [ ] Analytics dashboard returns data
- [ ] All Postman tests pass
- [ ] Automated script runs successfully

---

## 📞 Need Help?

### Check Logs

**Server logs:**
```bash
# In terminal where npm start is running
# Look for errors in red
```

**Docker logs:**
```bash
docker-compose logs postgres
docker-compose logs mongo
docker-compose logs rabbitmq
```

### Restart Everything

```bash
# Stop all
docker-compose down
Ctrl+C  # Stop node server

# Start fresh
docker-compose up -d postgres mongo rabbitmq
npm start
```

---

## 🎉 You're All Set!

**Files to use:**
- 📱 Postman: Import the `.json` files
- 🤖 Automation: Run `test-api.ps1`
- 📖 Reference: Check `QUICK_REFERENCE.md`
- 🔧 Troubleshooting: See `TESTING_GUIDE.md`
- 📦 Sample Data: Use files in `sample-data/` folder

**Happy Testing! 🚀**
