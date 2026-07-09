# Sample Test Data Files

This folder contains JSON files with sample request bodies for testing all API endpoints.

## 📁 Files

| File | Endpoint | Description |
|------|----------|-------------|
| `01-onboard-admin.json` | POST `/api/auth/onboard-super-admin` | Create super admin |
| `02-login.json` | POST `/api/auth/login` | Login credentials |
| `03-create-client.json` | POST `/api/admin/clients/onboard` | Create new client |
| `04-create-client-user.json` | POST `/api/admin/clients/:id/users` | Create client user |
| `05-create-api-key.json` | POST `/api/admin/clients/:id/api/keys` | Generate API key |
| `06-hit-success-200.json` | POST `/api/hit` | Successful API hit |
| `07-hit-error-500.json` | POST `/api/hit` | Server error hit |
| `08-hit-created-201.json` | POST `/api/hit` | Resource created hit |
| `09-hit-not-found-404.json` | POST `/api/hit` | Not found hit |

## 🚀 Usage

### With cURL:
```bash
curl -X POST http://localhost:3000/api/auth/onboard-super-admin \
  -H "Content-Type: application/json" \
  -d @sample-data/01-onboard-admin.json
```

### With PowerShell:
```powershell
$body = Get-Content "sample-data/01-onboard-admin.json" -Raw
Invoke-RestMethod -Uri "http://localhost:3000/api/auth/onboard-super-admin" `
  -Method POST `
  -ContentType "application/json" `
  -Body $body
```

### In Postman:
1. Open request
2. Go to Body → raw → JSON
3. Copy content from respective JSON file
4. Send request

## 📝 Notes

- Replace `:id` with actual `client_id` in URLs
- For API hit endpoints, add `x-api-key` header
- For authenticated endpoints, add `Authorization: Bearer {token}` header
- Timestamps in hit files can be updated to current time
