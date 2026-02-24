# Enterprise Talent Suite (ATS)

<p align="center">
  <h1>🏢 Enterprise-Grade Applicant Tracking System</h1>
</p>

<p align="center">
  <a href="https://github.com/enterprise-ats/ets-platform">
    <img src="https://img.shields.io/badge/Version-1.0.0-blue" alt="Version">
  </a>
  <a href="https://github.com/enterprise-ats/ets-platform/blob/main/LICENSE">
    <img src="https://img.shields.io/badge/License-Enterprise-green" alt="License">
  </a>
  <a href="https://github.com/enterprise-ats/ets-platform/actions">
    <img src="https://img.shields.io/badge/Build-Passing-green" alt="Build">
  </a>
  <a href="https://discord.gg/enterprise-ats">
    <img src="https://img.shields.io/badge/Community-Discord-purple" alt="Discord">
  </a>
</p>

## 📋 Overview

Enterprise Talent Suite is a comprehensive, multi-tenant SaaS Applicant Tracking System designed for enterprise organizations. Built with scalability, security, and modularity in mind, it supports hiring workflows from job posting to onboarding.

### Key Features

- ✅ **Resume Management** - AI-powered parsing and skill extraction
- ✅ **AI Screening** - Intelligent candidate matching and ranking
- ✅ **Video Interviews** - WebRTC-based virtual interviews with recording
- ✅ **Test Engine** - MCQ and coding assessments with proctoring
- ✅ **Workflow Automation** - Configurable approval workflows
- ✅ **Analytics Dashboard** - Real-time hiring metrics
- ✅ **Multi-Tenant SaaS** - White-label ready platform

---

## 🏗️ Architecture

### Technology Stack

| Layer | Technology |
|-------|------------|
| **Frontend** | React 18, TypeScript, Vite, TailwindCSS |
| **Backend** | Node.js (NestJS), Python (AI) |
| **Database** | PostgreSQL, MongoDB, Redis |
| **Search** | Elasticsearch |
| **File Storage** | MinIO (S3 compatible) |
| **Video** | WebRTC (mediasoup) |
| **Queue** | RabbitMQ |
| **Container** | Docker, Kubernetes |
| **Monitoring** | Prometheus, Grafana |

### Microservices Architecture

```
┌─────────────────────────────────────────────────────────────────────────┐
│                        API Gateway (Kong)                               │
├──────────┬──────────┬──────────┬──────────┬──────────┬───────────────┤
│  Auth    │   Job    │Candidate │  Video   │   Test   │    AI         │
│ Service  │ Service  │ Service  │ Service  │ Engine   │   Service     │
└──────────┴──────────┴──────────┴──────────┴──────────┴───────────────┘
```

---

## 🚀 Getting Started

### Prerequisites

- Docker and Docker Compose
- Node.js 18+
- PostgreSQL 15+
- Redis 7+
- Elasticsearch 8+

### Quick Start (Docker Compose)

```
bash
# Clone the repository
git clone https://github.com/enterprise-ats/ets-platform.git
cd enterprise-ats

# Copy environment variables
cp .env.example .env

# Start all services
docker-compose up -d

# Access the application
# Frontend: http://localhost
# API Gateway: http://localhost:8000
# Grafana: http://localhost:3000
# Portainer: http://localhost:9000
```

### Development Setup

```
bash
# Backend
cd backend
npm install
cp .env.example .env
npm run start:dev

# Frontend
cd frontend
npm install
cp .env.example .env
npm run dev
```

---

## 📁 Project Structure

```
enterprise-ats/
├── backend/                    # NestJS backend services
│   ├── src/
│   │   ├── auth/              # Authentication service
│   │   ├── users/             # User management
│   │   ├── jobs/              # Job management
│   │   ├── candidates/        # Candidate management
│   │   ├── interviews/        # Video interview
│   │   ├── tests/             # Test engine
│   │   ├── ai/                # AI services
│   │   ├── workflows/         # Workflow engine
│   │   └── ...
│   └── schema.sql             # Database schema
├── frontend/                   # React frontend
│   ├── src/
│   │   ├── components/        # Reusable components
│   │   ├── pages/              # Page components
│   │   ├── services/           # API services
│   │   ├── stores/              # State management
│   │   └── ...
│   └── nginx.conf              # Nginx configuration
├── config/                     # Configuration files
│   ├── kong/                   # Kong API Gateway
│   └── monitoring/             # Prometheus & Grafana
├── ai-service/                 # Python AI service
├── docker-compose.yml          # Docker Compose configuration
└── README.md                   # This file
```

---

## 🔐 Security

### Authentication
- Multi-factor authentication (TOTP, SMS)
- OAuth 2.0 / SSO (Google, Microsoft, LinkedIn)
- JWT with refresh tokens
- Session management with device tracking

### Authorization
- Role-based access control (RBAC)
- Attribute-based access control (ABAC)
- Row-level security for multi-tenancy

### Compliance
- GDPR ready with data export/deletion
- SOC 2 Type II compliant
- Audit logging
- Data encryption at rest and in transit

---

## 📊 Role & Access Matrix

| Feature | Super Admin | Org Admin | Hiring Manager | Recruiter | Candidate |
|---------|-------------|-----------|-----------------|-----------|------------|
| Platform Settings | ✓ | ✗ | ✗ | ✗ | ✗ |
| Organization | ✓ | ✓ | ✗ | ✗ | ✗ |
| Jobs (All) | ✓ | ✓ | Team | Assigned | Apply |
| Candidates (All) | ✓ | ✓ | Team | Assigned | Own |
| Interviews | ✓ | ✓ | ✓ | ✓ | Own |
| Analytics | Full | Org | Team | Self | ✗ |
| Billing | ✓ | ✓ | ✗ | ✗ | ✗ |

---

## 🔌 API Documentation

### Authentication Endpoints

```
POST   /api/auth/register        # Register new user
POST   /api/auth/login           # Email/password login
POST   /api/auth/refresh         # Refresh access token
POST   /api/auth/logout          # Logout
POST   /api/auth/mfa/setup       # Setup MFA
POST   /api/auth/mfa/verify      # Verify MFA
POST   /api/auth/sso/google      # Google SSO
POST   /api/auth/sso/microsoft   # Microsoft SSO
```

### Job Endpoints

```
GET    /api/jobs                 # List jobs
POST   /api/jobs                 # Create job
GET    /api/jobs/:id             # Get job details
PUT    /api/jobs/:id             # Update job
DELETE /api/jobs/:id             # Delete job
POST   /api/jobs/:id/publish     # Publish job
POST   /api/jobs/:id/close       # Close job
```

### Candidate Endpoints

```
GET    /api/candidates           # List candidates
POST   /api/candidates          # Create candidate
GET    /api/candidates/:id      # Get candidate
PUT    /api/candidates/:id      # Update candidate
GET    /api/candidates/search   # Search candidates
```

### Application Endpoints

```
GET    /api/applications         # List applications
POST   /api/applications        # Apply to job
GET    /api/applications/:id     # Get application
PUT    /api/applications/:id     # Update application
POST   /api/applications/:id/advance   # Advance stage
POST   /api/applications/:id/reject    # Reject candidate
```

### Interview Endpoints

```
GET    /api/interviews           # List interviews
POST   /api/interviews          # Schedule interview
GET    /api/interviews/:id      # Get interview
PUT    /api/interviews/:id      # Update interview
POST   /api/interviews/:id/start   # Start interview
POST   /api/interviews/:id/feedback  # Submit feedback
```

---

## 🤖 AI Features

### Resume Parsing
- Automatic skill extraction
- Experience timeline parsing
- Education normalization
- Contact information extraction

### Candidate Matching
- Job-candidate compatibility scoring
- Skill gap analysis
- Experience matching
- Cultural fit prediction

### Interview Analysis
- Sentiment analysis
- Speech-to-text transcription
- Eye contact detection
- Answer quality scoring

### Risk Detection
- Fake resume detection
- Employment gap analysis
- Duplicate candidate identification

---

## 📈 Scaling & Performance

### Horizontal Scaling
- All services are stateless
- Auto-scaling based on CPU/memory
- Database read replicas
- Redis caching layer

### Performance Targets
- API response time: < 200ms (p99)
- Video latency: < 150ms
- Concurrent users: 100,000+
- Resume parsing: < 5 seconds

---

## 💰 Pricing

| Feature | Starter | Professional | Enterprise |
|---------|---------|--------------|------------|
| Price | $299/mo | $799/mo | Custom |
| Jobs | 5 | 25 | Unlimited |
| Candidates | 500 | 5,000 | Unlimited |
| Users | 3 | 15 | Unlimited |
| Video Interviews | ✗ | ✓ | ✓ |
| AI Screening | ✗ | ✓ | ✓ |
| Code Testing | ✗ | ✓ | ✓ |
| SSO | ✗ | ✗ | ✓ |
| White-label | ✗ | ✗ | ✓ |
| SLA | 99.5% | 99.9% | 99.99% |

---

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

---

## 📞 Support

- **Documentation**: [docs.enterprise-ats.com](https://docs.enterprise-ats.com)
- **Discord**: [Join our community](https://discord.gg/enterprise-ats)
- **Email**: support@enterprise-ats.com
- **Status**: [status.enterprise-ats.com](https://status.enterprise-ats.com)

---

## 📄 License

Copyright © 2024 Enterprise Talent Suite. All rights reserved.

---

<p align="center">
  <sub>Built with ❤️ by the Enterprise ATS Team</sub>
</p>
