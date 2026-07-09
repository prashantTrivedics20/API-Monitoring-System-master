# 🗺️ API Endpoints Map

## Visual Overview

```
┌─────────────────────────────────────────────────────────────────┐
│                    API MONITORING SYSTEM                         │
│                   http://localhost:3000                          │
└─────────────────────────────────────────────────────────────────┘
                              │
         ┌────────────────────┼────────────────────┐
         │                    │                    │
         ▼                    ▼                    ▼
    ┌────────┐         ┌──────────┐        ┌──────────┐
    │ HEALTH │         │   AUTH   │        │  CLIENT  │
    └────────┘         └──────────┘        └──────────┘
         │                    │                    │
         │                    │                    │
    /health            /api/auth/*         /api/admin/clients/*
    /                                               │
                                                    │
         ┌──────────────────────────────────────────┴─────┐
         │                                                  │
         ▼                                                  ▼
    ┌────────┐                                      ┌──────────┐
    │  HIT   │                                      │ANALYTICS │
    └────────┘                                      └──────────┘
         │                                                  │
    /api/hit                                    /api/analytics/*
```

---

## 🎯 Endpoint Categories

### 1️⃣ Health & Info (No Auth)
```
GET  /health        → System health check
GET  /             → API information
```

### 2️⃣ Authentication
```
POST /api/auth/onboard-super-admin  → [No Auth] First-time setup
POST /api/auth/login                → [No Auth] Get JWT token
POST /api/auth/register             → [JWT - Super Admin] Create user
GET  /api/auth/profile              → [JWT] Get user info
GET  /api/auth/logout               → [No Auth] Logout
```

### 3️⃣ Client Management
```
POST /api/admin/clients/onboard                   → [JWT] Create client
POST /api/admin/clients/:id/users                 → [JWT] Create client user
POST /api/admin/clients/:id/api/keys              → [JWT] Generate API key
GET  /api/admin/clients/:id/api/keys              → [JWT] List API keys
```

### 4️⃣ API Hit Ingestion
```
POST /api/hit                                     → [API Key] Track API usage
```

### 5️⃣ Analytics
```
GET  /api/analytics/stats                         → [JWT] Get statistics
GET  /api/analytics/dashboard?timeRange=24h       → [JWT] Dashboard data
```

---

## 🔐 Authentication Types

### Bearer Token (JWT)
```http
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```
**Used for:** Auth, Client Management, Analytics

### API Key
```http
x-api-key: test_key_123
```
**Used for:** API Hit Ingestion

---

## 📊 Request Flow Diagram

### Flow 1: Admin Setup
```
┌──────────────┐
│  Admin User  │
└──────┬───────┘
       │
       │ 1. POST /api/auth/onboard-super-admin
       ▼
┌────────────────┐
│  Super Admin   │  (Gets JWT Token)
└──────┬─────────┘
       │
       │ 2. POST /api/admin/clients/onboard
       ▼
┌────────────────┐
│     Client     │  (Company registered)
└──────┬─────────┘
       │
       │ 3. POST /api/admin/clients/:id/api/keys
       ▼
┌────────────────┐
│    API Key     │  (Generated for client)
└────────────────┘
```

### Flow 2: API Hit Tracking
```
┌──────────────┐
│ Client's API │
└──────┬───────┘
       │
       │ POST /api/hit
       │ (with x-api-key header)
       ▼
┌─────────────────┐
│   RabbitMQ      │  (Message Queue)
└──────┬──────────┘
       │
       │ Consumer Process
       ▼
┌─────────────────┐         ┌─────────────────┐
│    MongoDB      │         │   PostgreSQL    │
│  (Raw Hits)     │         │  (Analytics)    │
└─────────────────┘         └─────────────────┘
       │                             │
       │                             │
       └──────────┬──────────────────┘
                  │
                  ▼
          ┌───────────────┐
          │   Dashboard   │
          │   Analytics   │
          └───────────────┘
```

### Flow 3: View Analytics
```
┌──────────────┐
│  Admin User  │
└──────┬───────┘
       │
       │ 1. POST /api/auth/login
       │    (Get JWT token)
       ▼
┌────────────────┐
│  Authenticated │
└──────┬─────────┘
       │
       │ 2. GET /api/analytics/dashboard?timeRange=24h
       │    (with Authorization header)
       ▼
┌─────────────────────────┐
│  Analytics Data:        │
│  - Total Hits           │
│  - Avg Latency          │
│  - Success Rate         │
│  - Top Endpoints        │
│  - Status Distribution  │
└─────────────────────────┘
```

---

## 🎭 User Roles & Permissions

```
┌─────────────────┐
│  SUPER_ADMIN    │  ← Can do everything
└────────┬────────┘
         │
         │ Can create ↓
         │
    ┌────┴─────┐
    │          │
    ▼          ▼
┌────────┐  ┌────────┐
│ ADMIN  │  │CLIENT  │
└────────┘  └───┬────┘
                │
                │ Has ↓
                │
           ┌────┴─────┐
           │          │
           ▼          ▼
      ┌────────┐  ┌─────────┐
      │ Users  │  │API Keys │
      └────────┘  └─────────┘
```

**Permissions:**
- `SUPER_ADMIN`: Create clients, users, API keys, view all analytics
- `ADMIN`: Manage clients, view analytics
- `CLIENT_USER`: View own client's analytics only

---

## 📦 Data Models

### User
```json
{
  "_id": "ObjectId",
  "username": "string",
  "email": "string",
  "password": "hashed",
  "role": "SUPER_ADMIN | ADMIN | CLIENT_USER",
  "clientId": "ObjectId (if CLIENT_USER)",
  "createdAt": "Date",
  "updatedAt": "Date"
}
```

### Client
```json
{
  "_id": "ObjectId",
  "name": "string",
  "email": "string",
  "description": "string",
  "isActive": "boolean",
  "createdAt": "Date",
  "updatedAt": "Date"
}
```

### API Key
```json
{
  "_id": "ObjectId",
  "clientId": "ObjectId",
  "key": "string (unique)",
  "name": "string",
  "description": "string",
  "isActive": "boolean",
  "createdAt": "Date",
  "lastUsedAt": "Date"
}
```

### API Hit
```json
{
  "_id": "ObjectId",
  "apiKeyId": "ObjectId",
  "clientId": "ObjectId",
  "endpoint": "string",
  "method": "GET | POST | PUT | DELETE",
  "statusCode": "number",
  "latency": "number (ms)",
  "timestamp": "Date",
  "metadata": {
    "userAgent": "string",
    "ipAddress": "string",
    "responseSize": "number"
  }
}
```

---

## 🔄 Status Codes

### Success Responses
- `200 OK` - Request successful
- `201 Created` - Resource created
- `204 No Content` - Successful deletion

### Client Errors
- `400 Bad Request` - Invalid input
- `401 Unauthorized` - No/invalid token
- `403 Forbidden` - Insufficient permissions
- `404 Not Found` - Resource not found
- `409 Conflict` - Resource already exists
- `422 Unprocessable Entity` - Validation failed
- `429 Too Many Requests` - Rate limit exceeded

### Server Errors
- `500 Internal Server Error` - Server issue
- `503 Service Unavailable` - Service down

---

## 📝 Response Format

### Success Response
```json
{
  "success": true,
  "data": {
    // Response data here
  },
  "message": "Success message"
}
```

### Error Response
```json
{
  "success": false,
  "message": "Error message",
  "statusCode": 400,
  "errors": [
    {
      "field": "email",
      "message": "Invalid email format"
    }
  ]
}
```

---

## 🎯 Query Parameters

### Analytics Dashboard
```
GET /api/analytics/dashboard?timeRange=24h
GET /api/analytics/dashboard?timeRange=7d
GET /api/analytics/dashboard?timeRange=30d
GET /api/analytics/dashboard?startDate=2026-07-01&endDate=2026-07-09
```

**timeRange options:**
- `1h` - Last 1 hour
- `24h` - Last 24 hours
- `7d` - Last 7 days
- `30d` - Last 30 days

**Custom range:**
- `startDate` - ISO 8601 date
- `endDate` - ISO 8601 date

---

## 🔧 Rate Limiting

### Ingest Endpoint
```
Endpoint: POST /api/hit
Limit: 100 requests per minute (configurable)
Header: X-RateLimit-Remaining
```

**When exceeded:**
```json
{
  "success": false,
  "message": "Too many requests, please try again later",
  "statusCode": 429
}
```

---

## 🎬 Complete Testing Sequence

```
1. Health Check
   GET /health

2. Onboard Super Admin
   POST /api/auth/onboard-super-admin
   → Save JWT token

3. Get Profile
   GET /api/auth/profile
   (Authorization: Bearer {token})

4. Create Client
   POST /api/admin/clients/onboard
   → Save client_id

5. Create Client User
   POST /api/admin/clients/:client_id/users

6. Generate API Key
   POST /api/admin/clients/:client_id/api/keys
   → Save api_key

7. Send API Hits (repeat 10+ times)
   POST /api/hit
   (x-api-key: {api_key})

8. View Statistics
   GET /api/analytics/stats

9. View Dashboard
   GET /api/analytics/dashboard?timeRange=24h

10. Logout
    GET /api/auth/logout
```

---

## 🎨 Color Code by Auth Type

- 🟢 **Green** - No Authentication
- 🔵 **Blue** - JWT Authentication
- 🟡 **Yellow** - API Key Authentication

```
🟢 GET  /health
🟢 GET  /
🟢 POST /api/auth/onboard-super-admin
🟢 POST /api/auth/login
🟢 GET  /api/auth/logout

🔵 POST /api/auth/register
🔵 GET  /api/auth/profile
🔵 POST /api/admin/clients/onboard
🔵 POST /api/admin/clients/:id/users
🔵 POST /api/admin/clients/:id/api/keys
🔵 GET  /api/admin/clients/:id/api/keys
🔵 GET  /api/analytics/stats
🔵 GET  /api/analytics/dashboard

🟡 POST /api/hit
```

---

**🎉 Complete API Endpoints Map!**
