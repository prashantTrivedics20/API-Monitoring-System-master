# 🚀 API Monitoring System - Quick Reference

## 📍 Base URL
```
http://localhost:3000
```

## 🔐 Authentication

### Default Credentials
- **Email:** `superadmin@example.com`
- **Password:** `SuperAdmin@123`

### Auth Headers
```
Authorization: Bearer {{jwt_token}}
```

### API Key Header (for hit ingestion)
```
x-api-key: {{api_key}}
```

---

## 📋 All Endpoints

### 🏥 Health & Info
| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| GET | `/health` | None | Health check |
| GET | `/` | None | API info |

### 🔐 Authentication
| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| POST | `/api/auth/onboard-super-admin` | None | First-time setup |
| POST | `/api/auth/login` | None | Login |
| POST | `/api/auth/register` | JWT (Super Admin) | Register new user |
| GET | `/api/auth/profile` | JWT | Get user profile |
| GET | `/api/auth/logout` | None | Logout |

### 👥 Client Management
| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| POST | `/api/admin/clients/onboard` | JWT | Create client |
| POST | `/api/admin/clients/:clientId/users` | JWT | Create client user |
| POST | `/api/admin/clients/:clientId/api/keys` | JWT | Create API key |
| GET | `/api/admin/clients/:clientId/api/keys` | JWT | Get all API keys |

### 📊 API Hit Ingestion
| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| POST | `/api/hit` | API Key | Ingest API hit |

### 📈 Analytics
| Method | Endpoint | Auth | Description |
|--------|----------|------|-------------|
| GET | `/api/analytics/stats` | JWT | Get statistics |
| GET | `/api/analytics/dashboard` | JWT | Get dashboard data |

---

## 📝 Sample Request Bodies

### Onboard Super Admin
```json
{
  "username": "superadmin",
  "email": "superadmin@example.com",
  "password": "SuperAdmin@123",
  "confirmPassword": "SuperAdmin@123"
}
```

### Login
```json
{
  "email": "superadmin@example.com",
  "password": "SuperAdmin@123"
}
```

### Register New User
```json
{
  "username": "admin1",
  "email": "admin1@example.com",
  "password": "Admin@123",
  "confirmPassword": "Admin@123",
  "role": "ADMIN"
}
```

### Create Client
```json
{
  "name": "Acme Corporation",
  "email": "contact@acme.com",
  "description": "E-commerce platform client"
}
```

### Create Client User
```json
{
  "username": "acme_user1",
  "email": "user1@acme.com",
  "password": "AcmeUser@123",
  "role": "CLIENT_USER"
}
```

### Create API Key
```json
{
  "name": "Production API Key",
  "description": "Main API key for production environment"
}
```

### Ingest API Hit
```json
{
  "endpoint": "/api/v1/users",
  "method": "GET",
  "statusCode": 200,
  "latency": 145,
  "timestamp": "2026-07-09T12:00:00.000Z",
  "metadata": {
    "userAgent": "Mozilla/5.0",
    "ipAddress": "192.168.1.100",
    "responseSize": 2048
  }
}
```

---

## 🎯 Testing Order

### Quick Start (5 steps)
```
1. POST /api/auth/onboard-super-admin  → Get JWT token
2. POST /api/admin/clients/onboard     → Get client_id
3. POST /api/admin/clients/:clientId/api/keys → Get api_key
4. POST /api/hit (with api_key)        → Send test data
5. GET /api/analytics/dashboard        → View results
```

### Full Testing Flow (13 steps)
```
1.  GET  /health
2.  GET  /
3.  POST /api/auth/onboard-super-admin
4.  GET  /api/auth/profile
5.  POST /api/admin/clients/onboard
6.  POST /api/admin/clients/:clientId/users
7.  POST /api/admin/clients/:clientId/api/keys
8.  GET  /api/admin/clients/:clientId/api/keys
9.  POST /api/hit (multiple times)
10. GET  /api/analytics/stats
11. GET  /api/analytics/dashboard?timeRange=24h
12. GET  /api/analytics/dashboard?timeRange=7d
13. GET  /api/auth/logout
```

---

## 🗄️ Database Access

### MongoDB
```bash
docker exec -it api-monitoring-mongo mongosh
use api_monitoring
db.apihits.find().limit(5)
```

### PostgreSQL
```bash
docker exec -it api-monitoring-postgres psql -U postgres -d api_monitoring
SELECT * FROM endpoint_metrics LIMIT 5;
```

### RabbitMQ UI
```
URL: http://localhost:15672
User: api_user
Pass: secure_password
```

### pgAdmin
```
URL: http://localhost:8080
Email: admin@example.com
Pass: admin
```

---

## 🛠️ Docker Commands

### Start Services
```bash
docker-compose up -d postgres mongo rabbitmq
```

### Check Status
```bash
docker-compose ps
```

### View Logs
```bash
docker-compose logs -f postgres
docker-compose logs -f mongo
docker-compose logs -f rabbitmq
```

### Stop Services
```bash
docker-compose down
```

### Reset Everything
```bash
docker-compose down -v
docker-compose up -d postgres mongo rabbitmq
```

---

## ⚡ Quick Commands

### Start Server
```bash
cd server
npm install
npm start
```

### Run Test Script
```bash
cd "c:\Users\Prashant trivedi\Downloads\API-Monitoring-System-master"
.\test-api.ps1
```

### Test with cURL

**Health Check:**
```bash
curl http://localhost:3000/health
```

**Onboard Admin:**
```bash
curl -X POST http://localhost:3000/api/auth/onboard-super-admin \
  -H "Content-Type: application/json" \
  -d "{\"username\":\"superadmin\",\"email\":\"admin@test.com\",\"password\":\"Admin@123\",\"confirmPassword\":\"Admin@123\"}"
```

**Ingest Hit:**
```bash
curl -X POST http://localhost:3000/api/hit \
  -H "Content-Type: application/json" \
  -H "x-api-key: test_key_123" \
  -d "{\"endpoint\":\"/test\",\"method\":\"GET\",\"statusCode\":200,\"latency\":100,\"timestamp\":\"2026-07-09T12:00:00Z\"}"
```

---

## 🔧 Troubleshooting

### Server won't start
```bash
# Check if .env is in correct location
ls server/.env

# Restart Docker services
docker-compose restart
```

### "Invalid API Key" error
- Use default: `test_key_123`
- Or create new key via `/api/admin/clients/:clientId/api/keys`

### "Unauthorized" error
- Login first to get JWT token
- Token expires in 24h (default)

### Port already in use
```bash
# Check ports
netstat -an | findstr "3000 5432 27017 5672"

# Stop conflicting services
docker-compose down
```

---

## 📦 File Locations

```
API-Monitoring-System-master/
├── server/
│   ├── .env                           ← Environment variables
│   ├── docker-compose.yml             ← Docker services
│   ├── package.json                   ← Dependencies
│   └── src/
│       └── server.js                  ← Main server file
├── dashboard/                         ← React frontend
├── API-Monitoring-System.postman_collection.json  ← Postman tests
├── API-Monitoring-System.postman_environment.json ← Postman env
├── test-api.ps1                       ← Automated test script
├── TESTING_GUIDE.md                   ← Full testing guide
└── QUICK_REFERENCE.md                 ← This file
```

---

## ✅ Success Checklist

- [ ] Docker services running (postgres, mongo, rabbitmq)
- [ ] Server started on port 3000
- [ ] Super admin created
- [ ] Client onboarded
- [ ] API key generated
- [ ] Test hits sent
- [ ] Analytics visible
- [ ] Postman collection imported

---

## 📞 Common Error Messages

| Error | Solution |
|-------|----------|
| `password authentication failed` | Check `.env` location (should be in `server/` not `server/src/`) |
| `Connection refused` | Start Docker services: `docker-compose up -d` |
| `Port 3000 already in use` | Stop other services or change PORT in `.env` |
| `Invalid API Key` | Use `test_key_123` or generate new key |
| `Unauthorized` | Login to get JWT token |
| `Super Admin already exists` | Use `/api/auth/login` instead |

---

**🎉 Happy Testing!**
