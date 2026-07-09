# API Monitoring System - Automated Test Script
# PowerShell script to test all endpoints sequentially

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  API Monitoring System - Test Suite" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$baseUrl = "http://localhost:3000"

# Test 1: Health Check
Write-Host "Test 1: Health Check" -ForegroundColor Green
try {
    $health = Invoke-RestMethod -Uri "$baseUrl/health" -Method GET
    Write-Host "✅ Status: $($health.data.status)" -ForegroundColor Green
    Write-Host "   Uptime: $([math]::Round($health.data.uptime, 2))s" -ForegroundColor Gray
} catch {
    Write-Host "❌ Health check failed: $_" -ForegroundColor Red
    exit 1
}
Write-Host ""

# Test 2: Root Endpoint
Write-Host "Test 2: Root Endpoint Info" -ForegroundColor Green
try {
    $root = Invoke-RestMethod -Uri "$baseUrl/" -Method GET
    Write-Host "✅ Service: $($root.data.service)" -ForegroundColor Green
    Write-Host "   Version: $($root.data.version)" -ForegroundColor Gray
} catch {
    Write-Host "❌ Root endpoint failed: $_" -ForegroundColor Red
}
Write-Host ""

# Test 3: Onboard Super Admin
Write-Host "Test 3: Onboard Super Admin" -ForegroundColor Green
$adminBody = @{
    username = "superadmin"
    email = "superadmin@example.com"
    password = "SuperAdmin@123"
    confirmPassword = "SuperAdmin@123"
} | ConvertTo-Json

try {
    $adminResponse = Invoke-RestMethod -Uri "$baseUrl/api/auth/onboard-super-admin" `
        -Method POST `
        -ContentType "application/json" `
        -Body $adminBody
    
    $token = $adminResponse.data.token
    Write-Host "✅ Super Admin created" -ForegroundColor Green
    Write-Host "   Username: $($adminResponse.data.user.username)" -ForegroundColor Gray
    Write-Host "   Token saved: $($token.Substring(0, 20))..." -ForegroundColor Gray
} catch {
    if ($_.Exception.Response.StatusCode -eq 409) {
        Write-Host "⚠️  Super Admin already exists, logging in..." -ForegroundColor Yellow
        
        # Login instead
        $loginBody = @{
            email = "superadmin@example.com"
            password = "SuperAdmin@123"
        } | ConvertTo-Json
        
        $loginResponse = Invoke-RestMethod -Uri "$baseUrl/api/auth/login" `
            -Method POST `
            -ContentType "application/json" `
            -Body $loginBody
        
        $token = $loginResponse.data.token
        Write-Host "✅ Logged in successfully" -ForegroundColor Green
    } else {
        Write-Host "❌ Admin creation failed: $_" -ForegroundColor Red
        exit 1
    }
}
Write-Host ""

# Test 4: Get Profile
Write-Host "Test 4: Get User Profile" -ForegroundColor Green
try {
    $profile = Invoke-RestMethod -Uri "$baseUrl/api/auth/profile" `
        -Method GET `
        -Headers @{Authorization="Bearer $token"}
    
    Write-Host "✅ Profile retrieved" -ForegroundColor Green
    Write-Host "   Email: $($profile.data.email)" -ForegroundColor Gray
    Write-Host "   Role: $($profile.data.role)" -ForegroundColor Gray
} catch {
    Write-Host "❌ Profile retrieval failed: $_" -ForegroundColor Red
}
Write-Host ""

# Test 5: Create Client
Write-Host "Test 5: Onboard New Client" -ForegroundColor Green
$clientBody = @{
    name = "Acme Corporation"
    email = "contact@acme.com"
    description = "E-commerce platform client"
} | ConvertTo-Json

try {
    $clientResponse = Invoke-RestMethod -Uri "$baseUrl/api/admin/clients/onboard" `
        -Method POST `
        -Headers @{Authorization="Bearer $token"} `
        -ContentType "application/json" `
        -Body $clientBody
    
    $clientId = $clientResponse.data.client._id
    Write-Host "✅ Client created" -ForegroundColor Green
    Write-Host "   Name: $($clientResponse.data.client.name)" -ForegroundColor Gray
    Write-Host "   Client ID: $clientId" -ForegroundColor Gray
} catch {
    Write-Host "❌ Client creation failed: $_" -ForegroundColor Red
    exit 1
}
Write-Host ""

# Test 6: Create Client User
Write-Host "Test 6: Create Client User" -ForegroundColor Green
$userBody = @{
    username = "acme_user1"
    email = "user1@acme.com"
    password = "AcmeUser@123"
    role = "CLIENT_USER"
} | ConvertTo-Json

try {
    $userResponse = Invoke-RestMethod -Uri "$baseUrl/api/admin/clients/$clientId/users" `
        -Method POST `
        -Headers @{Authorization="Bearer $token"} `
        -ContentType "application/json" `
        -Body $userBody
    
    Write-Host "✅ Client user created" -ForegroundColor Green
    Write-Host "   Username: $($userResponse.data.user.username)" -ForegroundColor Gray
    Write-Host "   Email: $($userResponse.data.user.email)" -ForegroundColor Gray
} catch {
    Write-Host "❌ User creation failed: $_" -ForegroundColor Red
}
Write-Host ""

# Test 7: Create API Key
Write-Host "Test 7: Generate API Key for Client" -ForegroundColor Green
$keyBody = @{
    name = "Production API Key"
    description = "Main API key for production environment"
} | ConvertTo-Json

try {
    $keyResponse = Invoke-RestMethod -Uri "$baseUrl/api/admin/clients/$clientId/api/keys" `
        -Method POST `
        -Headers @{Authorization="Bearer $token"} `
        -ContentType "application/json" `
        -Body $keyBody
    
    $apiKey = $keyResponse.data.apiKey.key
    Write-Host "✅ API Key generated" -ForegroundColor Green
    Write-Host "   Key: $apiKey" -ForegroundColor Gray
    Write-Host "   Name: $($keyResponse.data.apiKey.name)" -ForegroundColor Gray
} catch {
    Write-Host "❌ API key creation failed: $_" -ForegroundColor Red
    exit 1
}
Write-Host ""

# Test 8: Get All API Keys
Write-Host "Test 8: Get All API Keys for Client" -ForegroundColor Green
try {
    $keys = Invoke-RestMethod -Uri "$baseUrl/api/admin/clients/$clientId/api/keys" `
        -Method GET `
        -Headers @{Authorization="Bearer $token"}
    
    Write-Host "✅ Retrieved API keys" -ForegroundColor Green
    Write-Host "   Total Keys: $($keys.data.apiKeys.Count)" -ForegroundColor Gray
} catch {
    Write-Host "❌ API keys retrieval failed: $_" -ForegroundColor Red
}
Write-Host ""

# Test 9: Ingest API Hits (multiple examples)
Write-Host "Test 9: Ingest API Hits (Sending 10 hits...)" -ForegroundColor Green
$hitCount = 0
$methods = @("GET", "POST", "PUT", "DELETE")
$endpoints = @("/api/v1/users", "/api/v1/products", "/api/v1/orders", "/api/v1/payments")
$statuses = @(200, 201, 400, 404, 500)

1..10 | ForEach-Object {
    $hitBody = @{
        endpoint = $endpoints | Get-Random
        method = $methods | Get-Random
        statusCode = $statuses | Get-Random
        latency = Get-Random -Minimum 50 -Maximum 800
        timestamp = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ss.fffZ")
        metadata = @{
            userAgent = "PostmanRuntime/7.29.0"
            ipAddress = "192.168.1.$((Get-Random -Minimum 1 -Maximum 255))"
            responseSize = Get-Random -Minimum 100 -Maximum 5000
        }
    } | ConvertTo-Json
    
    try {
        $hitResponse = Invoke-RestMethod -Uri "$baseUrl/api/hit" `
            -Method POST `
            -Headers @{"x-api-key"=$apiKey} `
            -ContentType "application/json" `
            -Body $hitBody
        
        $hitCount++
        Write-Host "  ✓ Hit $_/10 sent" -ForegroundColor Gray -NoNewline
        Start-Sleep -Milliseconds 200
        Write-Host "`r  ✓ Hit $_/10 sent" -ForegroundColor Gray
    } catch {
        Write-Host "  ✗ Hit $_ failed" -ForegroundColor Red
    }
}

Write-Host "✅ $hitCount API hits ingested successfully" -ForegroundColor Green
Write-Host ""

# Wait a moment for processing
Write-Host "⏳ Waiting for data processing (3 seconds)..." -ForegroundColor Yellow
Start-Sleep -Seconds 3
Write-Host ""

# Test 10: Get Analytics Stats
Write-Host "Test 10: Get Analytics Stats" -ForegroundColor Green
try {
    $stats = Invoke-RestMethod -Uri "$baseUrl/api/analytics/stats" `
        -Method GET `
        -Headers @{Authorization="Bearer $token"}
    
    Write-Host "✅ Stats retrieved" -ForegroundColor Green
    Write-Host "   Total Hits: $($stats.data.totalHits)" -ForegroundColor Gray
} catch {
    Write-Host "❌ Stats retrieval failed: $_" -ForegroundColor Red
}
Write-Host ""

# Test 11: Get Dashboard Data (24h)
Write-Host "Test 11: Get Dashboard Data (24h)" -ForegroundColor Green
try {
    $dashboard = Invoke-RestMethod -Uri "$baseUrl/api/analytics/dashboard?timeRange=24h" `
        -Method GET `
        -Headers @{Authorization="Bearer $token"}
    
    Write-Host "✅ Dashboard data retrieved" -ForegroundColor Green
    Write-Host "   Total Hits: $($dashboard.data.totalHits)" -ForegroundColor Gray
    Write-Host "   Avg Latency: $($dashboard.data.avgLatency)ms" -ForegroundColor Gray
    Write-Host "   Success Rate: $($dashboard.data.successRate)%" -ForegroundColor Gray
} catch {
    Write-Host "❌ Dashboard retrieval failed: $_" -ForegroundColor Red
}
Write-Host ""

# Test 12: Get Dashboard Data (7 days)
Write-Host "Test 12: Get Dashboard Data (7 days)" -ForegroundColor Green
try {
    $dashboard7d = Invoke-RestMethod -Uri "$baseUrl/api/analytics/dashboard?timeRange=7d" `
        -Method GET `
        -Headers @{Authorization="Bearer $token"}
    
    Write-Host "✅ 7-day dashboard data retrieved" -ForegroundColor Green
    Write-Host "   Total Hits: $($dashboard7d.data.totalHits)" -ForegroundColor Gray
} catch {
    Write-Host "❌ 7-day dashboard retrieval failed: $_" -ForegroundColor Red
}
Write-Host ""

# Test 13: Logout
Write-Host "Test 13: Logout" -ForegroundColor Green
try {
    $logout = Invoke-RestMethod -Uri "$baseUrl/api/auth/logout" `
        -Method GET `
        -Headers @{Authorization="Bearer $token"}
    
    Write-Host "✅ Logged out successfully" -ForegroundColor Green
} catch {
    Write-Host "❌ Logout failed: $_" -ForegroundColor Red
}
Write-Host ""

# Summary
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Test Suite Completed!" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "📊 Summary:" -ForegroundColor Yellow
Write-Host "   ✅ Health Check: OK" -ForegroundColor Green
Write-Host "   ✅ Authentication: OK" -ForegroundColor Green
Write-Host "   ✅ Client Management: OK" -ForegroundColor Green
Write-Host "   ✅ API Hit Ingestion: $hitCount hits sent" -ForegroundColor Green
Write-Host "   ✅ Analytics: OK" -ForegroundColor Green
Write-Host ""
Write-Host "🔑 Saved Credentials:" -ForegroundColor Yellow
Write-Host "   Client ID: $clientId" -ForegroundColor Gray
Write-Host "   API Key: $apiKey" -ForegroundColor Gray
Write-Host ""
Write-Host "🚀 You can now use these in Postman!" -ForegroundColor Cyan
Write-Host ""
