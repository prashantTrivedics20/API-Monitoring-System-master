# 📊 API Monitoring System

A comprehensive real-time API monitoring and analytics system built with Node.js, MongoDB, PostgreSQL, and RabbitMQ. Track API hits, analyze performance metrics, and visualize usage patterns with an intuitive dashboard.

![Node.js](https://img.shields.io/badge/Node.js-18+-green)
![License](https://img.shields.io/badge/license-MIT-blue)
![Docker](https://img.shields.io/badge/Docker-Ready-blue)

## 🚀 Features

- ✅ **Real-time API Hit Tracking** - Monitor every API request in real-time
- 📊 **Advanced Analytics Dashboard** - Visualize metrics with charts and graphs
- 🔐 **Multi-level Authentication** - JWT-based auth with role-based access control
- 👥 **Client Management** - Manage multiple clients and their API keys
- 📈 **Performance Metrics** - Track latency, success rates, and error patterns
- 🔑 **API Key Management** - Generate and manage API keys per client
- 🐰 **Message Queue Integration** - Async processing with RabbitMQ
- 🐳 **Docker Support** - Easy deployment with Docker Compose
- 📝 **Comprehensive Testing** - Postman collection and automated tests included

## 🏗️ Architecture

```
┌─────────────┐     ┌──────────────┐     ┌─────────────┐
│   Client    │────▶│  API Server  │────▶│  RabbitMQ   │
│ (API Hits)  │     │  (Ingest)    │     │   (Queue)   │
└─────────────┘     └──────────────┘     └──────┬──────┘
                                                  │
                                                  ▼
                                         ┌────────────────┐
                                         │   Consumer     │
                                         │  (Processor)   │
                                         └────────┬───────┘
                                                  │
                            ┌─────────────────────┴──────────────────┐
                            ▼                                        ▼
                    ┌──────────────┐                        ┌──────────────┐
                    │   MongoDB    │                        │ PostgreSQL   │
                    │  (Raw Data)  │                        │ (Analytics)  │
                    └──────────────┘                        └──────────────┘
                            │                                        │
                            └──────────────┬─────────────────────────┘
                                           ▼
                                   ┌──────────────┐
                                   │  Dashboard   │
                                   │  (Frontend)  │
                                   └──────────────┘
```

## 🛠️ Tech Stack

### Backend
- **Node.js** (v18+) - Runtime environment
- **Express.js** - Web framework
- **MongoDB** - NoSQL database for raw hit data
- **PostgreSQL** - Relational database for analytics
- **RabbitMQ** - Message queue for async processing

### Frontend
- **React** - UI framework
- **Vite** - Build tool
- **Recharts** - Data visualization
- **SCSS** - Styling

### DevOps
- **Docker & Docker Compose** - Containerization
- **Nodemon** - Development auto-reload

## 📋 Prerequisites

- **Node.js** 18+ installed
- **Docker Desktop** installed and running
- **Git** for version control
- **Postman** (optional, for API testing)

## 🚀 Quick Start

### 1. Clone the Repository

```bash
git clone https://github.com/YOUR_USERNAME/API-Monitoring-System.git
cd API-Monitoring-System
```

### 2. Start Docker Services

```bash
cd server
docker-compose up -d postgres mongo rabbitmq
```

Verify services are running:
```bash
docker-compose ps
```

### 3. Setup Backend

```bash
# Install dependencies
npm install

# Start the server
npm start
```

The server will start on `http://localhost:3000`

### 4. Setup Frontend (Optional)

```bash
cd ../dashboard
npm install
npm run dev
```

The dashboard will start on `http://localhost:5173`

## 🧪 Testing

### Using Postman

1. Import the collection: `API-Monitoring-System.postman_collection.json`
2. Import the environment: `API-Monitoring-System.postman_environment.json`
3. Set environment to "API Monitoring - Local Development"
4. Run requests in order (see [HOW_TO_TEST.md](HOW_TO_TEST.md))

### Using Automated Script

```powershell
# Run automated test suite
.\test-api.ps1
```

### Manual Testing

```bash
# Health check
curl http://localhost:3000/health

# Onboard super admin
curl -X POST http://localhost:3000/api/auth/onboard-super-admin \
  -H "Content-Type: application/json" \
  -d @sample-data/01-onboard-admin.json
```

## 📚 Documentation

- **[HOW_TO_TEST.md](HOW_TO_TEST.md)** - Complete testing guide
- **[TESTING_GUIDE.md](TESTING_GUIDE.md)** - Detailed testing with troubleshooting
- **[QUICK_REFERENCE.md](QUICK_REFERENCE.md)** - API quick reference
- **[API_ENDPOINTS_MAP.md](API_ENDPOINTS_MAP.md)** - Visual API documentation

## 🔐 Authentication

### Default Credentials

**Super Admin:**
- Email: `superadmin@example.com`
- Password: `SuperAdmin@123`

### API Keys

Default API keys (configured in `.env`):
- `test_key_123`
- `test_key_456`

## 🌐 API Endpoints

### Health & Info
- `GET /health` - Health check
- `GET /` - API information

### Authentication
- `POST /api/auth/onboard-super-admin` - First-time setup
- `POST /api/auth/login` - Login
- `POST /api/auth/register` - Register new user
- `GET /api/auth/profile` - Get profile
- `GET /api/auth/logout` - Logout

### Client Management
- `POST /api/admin/clients/onboard` - Create client
- `POST /api/admin/clients/:id/users` - Create client user
- `POST /api/admin/clients/:id/api/keys` - Generate API key
- `GET /api/admin/clients/:id/api/keys` - List API keys

### API Hit Ingestion
- `POST /api/hit` - Track API hit

### Analytics
- `GET /api/analytics/stats` - Get statistics
- `GET /api/analytics/dashboard` - Get dashboard data

## 🐳 Docker Services

### Available Services

```bash
# Start all services
docker-compose up -d

# View logs
docker-compose logs -f postgres

# Stop services
docker-compose down

# Reset everything (⚠️ deletes data)
docker-compose down -v
```

### Service URLs

- **API Server:** http://localhost:3000
- **MongoDB:** mongodb://localhost:27017
- **PostgreSQL:** localhost:5432
- **RabbitMQ:** amqp://localhost:5672
- **RabbitMQ Management:** http://localhost:15672
- **pgAdmin:** http://localhost:8080

## 🔧 Configuration

### Environment Variables

Create `.env` file in `server/` directory:

```env
NODE_ENV=development
PORT=3000

# MongoDB
MONGO_URI=mongodb://localhost:27017/api_monitoring
MONGO_DB_NAME=api_monitoring

# PostgreSQL
PG_HOST=localhost
PG_PORT=5432
PG_DATABASE=api_monitoring
PG_USER=postgres
PG_PASSWORD=your_password

# RabbitMQ
RABBITMQ_URL=amqp://api_user:secure_password@localhost:5672/api_monitoring
RABBITMQ_QUEUE=api_hits

# JWT
JWT_SECRET=your_super_secret_jwt_key
JWT_EXPIRES_IN=24h

# API Keys
VALID_API_KEYS=test_key_123,test_key_456

# Rate Limiting
RATE_LIMIT_WINDOW_MS=60000
RATE_LIMIT_MAX_REQUESTS=100
```

## 📊 Sample Request

### Track an API Hit

```bash
curl -X POST http://localhost:3000/api/hit \
  -H "Content-Type: application/json" \
  -H "x-api-key: test_key_123" \
  -d '{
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
  }'
```

## 🎯 Use Cases

- **API Performance Monitoring** - Track response times and identify bottlenecks
- **Usage Analytics** - Monitor API usage patterns and trends
- **Error Tracking** - Identify and analyze API failures
- **Client Billing** - Track API usage per client for billing
- **SLA Monitoring** - Ensure API meets performance SLAs
- **Capacity Planning** - Analyze traffic patterns for scaling decisions

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📝 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 👨‍💻 Author

**Your Name**
- GitHub: [@yourusername](https://github.com/yourusername)
- LinkedIn: [Your LinkedIn](https://linkedin.com/in/yourprofile)

## 🙏 Acknowledgments

- Built with ❤️ using modern technologies
- Inspired by enterprise API monitoring solutions
- Thanks to the open-source community

## 📞 Support

For support, email your-email@example.com or open an issue in the repository.

## 🗺️ Roadmap

- [ ] WebSocket support for real-time updates
- [ ] Email alerts for critical errors
- [ ] Advanced filtering and search
- [ ] Export reports (PDF, CSV)
- [ ] Multi-tenancy support
- [ ] GraphQL API support
- [ ] Custom dashboards per client
- [ ] Machine learning for anomaly detection

---

**⭐ Star this repository if you find it helpful!**
