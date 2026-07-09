# 🧪 API Monitoring System - Complete Testing Guide

## 📦 Prerequisites

- Node.js installed
- Docker Desktop installed and running
- Postman installed

## 🚀 Step-by-Step Setup & Testing

### Step 1: Start All Services

```bash
# Navigate to server directory
cd "c:\Users\Prashant trivedi\Downloads\API-Monitoring-System-master\server"

# Start all Docker services (PostgreSQL, MongoDB, RabbitMQ)
docker-compose up -d postgres mongo rabbitmq

# Verify all services are running
docker-compose ps

# Expected output: All services should show "Up" status
```

### Step 2: Start the Node.js Server

```bash
# Install dependencies (first time only)
npm install

# Start the server
npm start

# Expected output:
# ✅ MongoDB connected
# ✅ PG connected successfully
# ✅ RabbitMQ connected
# ✅ Server started on port 3000
```

### Step 3: Verify Services are Healthy

**Check Health Endpoint:**
```bash
curl http://localhost:3000/health
```

**Expected Response:**
```json
{
  "success": true,
  "data": {
    "status": "healthy",
    "timestamp": "2026-07-09T12:41:01.000Z",
    "uptime": 123.456
  },
  "message": "Service is healthy"
}
```

---

## 🧪 Testing Flow with Postman

### **Test Sequence:**

1. **Health Check** ✅
   - Verify system is running

2. **Authentication Flow** 🔐
   - Onboard Super Admin (first time only)
   - Login
   - Get Profile

3. **Client Management Flow** 👥
   - Create Client
   - Create Client User
   - Create API Key for Client
   - Get All API Keys

4. **API Hit Ingestion Flow** 📊
   - Send test API hits (using API Key)
   - Send multiple hits with different status codes

5. **Analytics Flow** 📈
   - Get Stats
   - Get Dashboard Data

---

## 📝 Detailed Test Cases

### Test Case 1: Initial Setup
**Order:** Run these in sequence

1. **Onboard Super Admin**
   - Endpoint: `POST /api/auth/onboard-super-admin`
   - Run ONLY ONCE during initial setup
   - JWT token will be auto-saved

2. **Login** (for subsequent sessions)
   - Endpoint: `POST /api/auth/login`
   - Use when server restarts
   - JWT token will be auto-saved

### Test Case 2: Client Onboarding
**Prerequisite:** Must be logged in as Super Admin

1. **Create Client**
   - Endpoint: `POST /api/admin/clients/onboard`
   - Client ID will be auto-saved
   
2. **Create Client User**
   - Endpoint: `POST /api/admin/clients/:clientId/users`
   - Uses saved Client ID

3. **Generate API Key**
   - Endpoint: `POST /api/admin/clients/:clientId/api/keys`
   - API Key will be auto-saved

### Test Case 3: API Hit Tracking
**Prerequisite:** Must have valid API Key

1. **Send Success Hit (200)**
   - Endpoint: `POST /api/hit`
   - Uses x-api-key header
   
2. **Send Error Hit (500)**
   - Test error tracking

3. **Send Multiple Hits**
   - Generate traffic for analytics

### Test Case 4: View Analytics
**Prerequisite:** Must be logged in + have some API hits

1. **Get Stats**
   - Endpoint: `GET /api/analytics/stats`
   
2. **Get Dashboard (24h)**
   - Endpoint: `GET /api/analytics/dashboard?timeRange=24h`

3. **Get Dashboard (7 days)**
   - Endpoint: `GET /api/analytics/dashboard?timeRange=7d`

---

## 🔍 Troubleshooting

### Issue 1: "Password authentication failed"
**Solution:** 
- Ensure `.env` file is in `server/` directory (not `server/src/`)
- Restart server after moving `.env`

### Issue 2: "Connection refused"
**Solution:**
```bash
# Check if Docker services are running
docker-compose ps

# Restart services if needed
docker-compose restart postgres mongo rabbitmq
```

### Issue 3: "Invalid API Key"
**Solution:**
- Use the API key from "Create API Key" response
- OR use default: `test_key_123` (from .env VALID_API_KEYS)
- Ensure `x-api-key` header is set

### Issue 4: "Unauthorized"
**Solution:**
- Login first to get JWT token
- Token is auto-saved in Postman collection variables
- Check if `{{jwt_token}}` variable has value

---

## 🎯 Quick Test Commands

### Test 1: Health Check
```bash
curl http://localhost:3000/health
```

### Test 2: Onboard Super Admin
```bash
curl -X POST http://localhost:3000/api/auth/onboard-super-admin \
  -H "Content-Type: application/json" \
  -d "{\"username\":\"superadmin\",\"email\":\"admin@test.com\",\"password\":\"Admin@123\",\"confirmPassword\":\"Admin@123\"}"
```

### Test 3: Login
```bash
curl -X POST http://localhost:3000/api/auth/login \
  -H "Content-Type: application/json" \
  -d "{\"email\":\"admin@test.com\",\"password\":\"Admin@123\"}"
```

### Test 4: Ingest API Hit (with default API key)
```bash
curl -X POST http://localhost:3000/api/hit \
  -H "Content-Type: application/json" \
  -H "x-api-key: test_key_123" \
  -d "{\"endpoint\":\"/test\",\"method\":\"GET\",\"statusCode\":200,\"latency\":100,\"timestamp\":\"2026-07-09T12:00:00Z\"}"
```

---

## 📊 Expected Data Flow

```
1. Super Admin Login
   ↓
2. Create Client (Company)
   ↓
3. Create Client User
   ↓
4. Generate API Key for Client
   ↓
5. Client uses API Key to send hit data
   ↓
6. Data stored in MongoDB + PostgreSQL
   ↓
7. View analytics in Dashboard
```

---

## 🗄️ Database Access

### MongoDB (for raw data)
```bash
# Connect to MongoDB container
docker exec -it api-monitoring-mongo mongosh

# Use database
use api_monitoring

# View collections
show collections

# View API hits
db.apihits.find().limit(5)
```

### PostgreSQL (for analytics)
```bash
# Connect to PostgreSQL container
docker exec -it api-monitoring-postgres psql -U postgres -d api_monitoring

# View tables
\dt

# View endpoint metrics
SELECT * FROM endpoint_metrics LIMIT 5;
```

### RabbitMQ Management UI
- URL: http://localhost:15672
- Username: `api_user`
- Password: `secure_password`

### pgAdmin (PostgreSQL Web UI)
- URL: http://localhost:8080
- Email: `admin@example.com`
- Password: `admin`

---

## ✅ Success Criteria

After running all tests, you should have:

- ✅ Super Admin account created
- ✅ At least 1 client onboarded
- ✅ At least 1 API key generated
- ✅ Multiple API hits recorded
- ✅ Analytics data visible in dashboard
- ✅ All services running without errors

---

## 🎬 Complete Testing Script

Run this in PowerShell for automated testing:

```powershell
# 1. Health check
Write-Host "Testing Health..." -ForegroundColor Green
curl http://localhost:3000/health

# 2. Onboard admin
Write-Host "`nOnboarding Super Admin..." -ForegroundColor Green
$adminResponse = Invoke-RestMethod -Uri "http://localhost:3000/api/auth/onboard-super-admin" `
  -Method POST `
  -ContentType "application/json" `
  -Body '{"username":"admin","email":"admin@test.com","password":"Admin@123","confirmPassword":"Admin@123"}'

$token = $adminResponse.data.token
Write-Host "Token: $token"

# 3. Create client
Write-Host "`nCreating Client..." -ForegroundColor Green
$clientResponse = Invoke-RestMethod -Uri "http://localhost:3000/api/admin/clients/onboard" `
  -Method POST `
  -Headers @{Authorization="Bearer $token"} `
  -ContentType "application/json" `
  -Body '{"name":"Test Company","email":"test@company.com","description":"Test client"}'

$clientId = $clientResponse.data.client._id
Write-Host "Client ID: $clientId"

# 4. Create API key
Write-Host "`nCreating API Key..." -ForegroundColor Green
$keyResponse = Invoke-RestMethod -Uri "http://localhost:3000/api/admin/clients/$clientId/api/keys" `
  -Method POST `
  -Headers @{Authorization="Bearer $token"} `
  -ContentType "application/json" `
  -Body '{"name":"Test Key","description":"Testing"}'

$apiKey = $keyResponse.data.apiKey.key
Write-Host "API Key: $apiKey"

# 5. Send test hits
Write-Host "`nSending API Hits..." -ForegroundColor Green
1..10 | ForEach-Object {
  $status = @(200, 201, 400, 500) | Get-Random
  $latency = Get-Random -Minimum 50 -Maximum 500
  
  Invoke-RestMethod -Uri "http://localhost:3000/api/hit" `
    -Method POST `
    -Headers @{"x-api-key"=$apiKey} `
    -ContentType "application/json" `
    -Body "{`"endpoint`":`"/api/test`",`"method`":`"GET`",`"statusCode`":$status,`"latency`":$latency,`"timestamp`":`"$(Get-Date -Format 'yyyy-MM-ddTHH:mm:ssZ')`"}"
  
  Write-Host "Hit $_/10 sent (Status: $status)"
}

# 6. Get analytics
Write-Host "`nFetching Analytics..." -ForegroundColor Green
$analytics = Invoke-RestMethod -Uri "http://localhost:3000/api/analytics/dashboard?timeRange=24h" `
  -Headers @{Authorization="Bearer $token"}

Write-Host "Total Hits: $($analytics.data.totalHits)"
Write-Host "Avg Latency: $($analytics.data.avgLatency)ms"

Write-Host "`n✅ All tests completed successfully!" -ForegroundColor Green
```

---

## 📞 Support

If you encounter issues:
1. Check server logs: `npm start` output
2. Check Docker logs: `docker-compose logs`
3. Verify `.env` file location: `server/.env` (not in `src/`)
4. Ensure all ports are free: 3000, 5432, 27017, 5672
