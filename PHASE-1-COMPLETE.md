# PHASE 1: ENVIRONMENT SETUP - COMPLETE ✅

## Overview
This directory contains the complete project structure for the TPA Insurance Claim Processing System. Phase 1 has set up all configuration files and directory structure needed for development.

## What Has Been Created

### Backend (Spring Boot)
```
backend/
├── pom.xml                              ✅ Maven configuration with all dependencies
├── Dockerfile                           ✅ Multi-stage Docker build
├── src/main/
│   ├── java/com/tpa/claim/
│   │   └── TpaClaimProcessingApplication.java  ✅ Main Spring Boot entry point
│   └── resources/
│       └── application.yml              ✅ Application configuration
└── database/
    └── schema.sql                       ✅ Complete PostgreSQL schema (8 tables)
```

### Frontend (React + Vite)
```
frontend/
├── package.json                         ✅ npm dependencies
├── vite.config.js                       ✅ Vite build configuration
├── Dockerfile                           ✅ Multi-stage Docker build
├── nginx.conf                           ✅ Nginx configuration
└── src/                                 (to be created in Phase 13)
```

### Docker & Deployment
```
docker-compose.yml                       ✅ Multi-container orchestration
.env.example                             ✅ Environment variable template
.gitignore                               ✅ Git ignore rules
```

## Prerequisites

Before continuing, ensure you have installed:

### Required
- ✅ **Java 21 or higher**
  ```bash
  java -version
  ```

- ✅ **Maven 3.8+**
  ```bash
  mvn -version
  ```

- ✅ **Node.js 18+ and npm**
  ```bash
  node -version
  npm -version
  ```

- ✅ **PostgreSQL 13+**
  ```bash
  psql --version
  ```

- ✅ **Docker & Docker Compose** (optional, for containerization)
  ```bash
  docker --version
  docker compose --version
  ```

## Setup Instructions

### Step 1: Clone/Copy Repository

The project structure is now ready. Navigate to the root directory:

```bash
cd "TPA Insurance Claim Processing"
```

### Step 2: Configure Environment Variables

Copy the example environment file:

```bash
# Windows
copy .env.example .env

# Linux/Mac
cp .env.example .env
```

Edit `.env` with your settings (most defaults work for development):

```env
DB_HOST=localhost
DB_PORT=5432
DB_NAME=tpa_claim
DB_USER=postgres
DB_PASSWORD=postgres
```

### Step 3: Create PostgreSQL Database

Open PostgreSQL command line or use a tool like pgAdmin:

```sql
-- Connect to PostgreSQL as admin
-- Create the database
CREATE DATABASE tpa_claim OWNER postgres;

-- Connect to the new database and run schema
\c tpa_claim
\i backend/database/schema.sql
```

Or using command line:

```bash
# Create database
createdb -U postgres tpa_claim

# Load schema
psql -U postgres -d tpa_claim -f backend/database/schema.sql
```

### Step 4: Verify Database Setup

```bash
# Connect to database
psql -U postgres -d tpa_claim

# In PostgreSQL console:
\dt                    # List tables (should show 8 tables)
SELECT COUNT(*) FROM policy;  # Should show sample data
\q                     # Quit
```

### Step 5: Build Backend

```bash
cd backend
mvn clean compile
cd ..
```

This will download all dependencies from Maven Central. **First run may take 5-10 minutes.**

### Step 6: Install Frontend Dependencies

```bash
cd frontend
npm install
cd ..
```

This will install all React dependencies. **First run may take 3-5 minutes.**

### Step 7: Verify Compilation

#### Test Backend
```bash
cd backend
mvn compile
# Should complete with "BUILD SUCCESS"
cd ..
```

#### Test Frontend
```bash
cd frontend
npm run build
# Should complete with "built in X seconds"
cd ..
```

## Running the Application

### Option A: Traditional Development (Not Docker)

**Terminal 1 - PostgreSQL** (if not already running)
```bash
# Windows
pg_ctl -D "C:\Program Files\PostgreSQL\15\data" start

# Linux/Mac - Already running typically
```

**Terminal 2 - Backend**
```bash
cd backend
mvn spring-boot:run
# Wait for: "Started TpaClaimProcessingApplication in X.XXX seconds"
# Backend will be available at http://localhost:8080
```

**Terminal 3 - Frontend**
```bash
cd frontend
npm run dev
# Wait for: "VITE v4.x.x ready in XXX ms"
# Frontend will be available at http://localhost:5173
```

Access the application:
- Frontend: http://localhost:5173
- Backend API: http://localhost:8080
- API Docs: http://localhost:8080/swagger-ui.html
- Health Check: http://localhost:8080/actuator/health

### Option B: Docker Containers (Recommended)

From the root directory:

```bash
# Build and start all services
docker compose up --build

# Wait for all services to be healthy
# Then access:
# - Frontend: http://localhost
# - Backend: http://localhost/api
# - API Docs: http://localhost/api/swagger-ui.html
```

To stop:
```bash
docker compose down
```

To view logs:
```bash
docker compose logs -f backend
docker compose logs -f frontend
docker compose logs -f postgres
```

## Phase 1 Checkpoint Verification

✅ **Verify all the following:**

- [ ] **Backend Project Compiles**
  ```bash
  cd backend && mvn clean compile && cd ..
  ```
  Expected: `BUILD SUCCESS`

- [ ] **Frontend Builds**
  ```bash
  cd frontend && npm run build && cd ..
  ```
  Expected: Built files in `frontend/dist`

- [ ] **Database Schema Created**
  ```bash
  psql -U postgres -d tpa_claim -c "\dt"
  ```
  Expected: 8 tables (policy, claim, document, claim_form_data, discharge_summary, hospital_bill, claim_decision, rule_result)

- [ ] **Sample Data Loaded**
  ```bash
  psql -U postgres -d tpa_claim -c "SELECT COUNT(*) FROM policy;"
  ```
  Expected: 4 rows

- [ ] **Backend Starts**
  ```bash
  cd backend && timeout 30 mvn spring-boot:run && cd ..
  ```
  Expected: Application starts without errors

- [ ] **API Documentation Available**
  - Start backend: `mvn spring-boot:run`
  - Visit: http://localhost:8080/swagger-ui.html
  - Should see API endpoints

## Phase 1 Deliverables Summary

| Component | Status | Location |
|-----------|--------|----------|
| Maven Project Setup | ✅ Complete | backend/pom.xml |
| Spring Boot Configuration | ✅ Complete | backend/src/main/resources/application.yml |
| PostgreSQL Schema | ✅ Complete | backend/database/schema.sql |
| React + Vite Setup | ✅ Complete | frontend/package.json, vite.config.js |
| Docker Configuration | ✅ Complete | docker-compose.yml, Dockerfiles |
| Environment Configuration | ✅ Complete | .env.example |
| Git Configuration | ✅ Complete | .gitignore |

## Next Steps: Phase 2

When Phase 1 is complete, proceed to **Phase 2: Database & Entity Implementation**

Phase 2 will create:
- All JPA entity classes (8 entities)
- All repository interfaces (8 repositories)
- Database initialization scripts
- Entity relationship mappings

Expected duration: 3 days

## Troubleshooting

### Maven build fails
```bash
# Clear Maven cache
mvn clean

# Verify Java version
java -version  # Should be 21+

# Try building again
mvn clean compile
```

### PostgreSQL connection fails
```bash
# Test connection
psql -U postgres -d tpa_claim -c "SELECT 1"

# If failed, verify:
# 1. PostgreSQL is running
# 2. Credentials in .env match your setup
# 3. Database exists: psql -l
```

### npm dependencies fail
```bash
# Clear cache and reinstall
npm cache clean --force
rm -rf node_modules
npm install
```

### Docker build fails
```bash
# Clean build
docker compose down
docker system prune
docker compose up --build
```

## Common Commands

```bash
# Backend
cd backend
mvn clean compile          # Build
mvn spring-boot:run        # Run
mvn test                   # Test
mvn clean package         # Package JAR
cd ..

# Frontend  
cd frontend
npm install               # Install
npm run dev              # Development server
npm run build            # Build
npm run preview          # Preview build
cd ..

# Docker
docker compose up --build    # Start all services
docker compose down          # Stop services
docker compose logs backend  # View logs
docker ps                    # List running containers
```

## Architecture

```
┌──────────────────────┐
│  React Frontend      │
│  (Vite, Port 5173)   │
└──────────┬───────────┘
           │ HTTP REST
┌──────────▼────────────────────┐
│  Spring Boot Backend           │
│  (Java 21, Port 8080)          │
│  - Controllers                 │
│  - Services                    │
│  - Repositories                │
└──────────┬──────────────────────┘
           │ JDBC
┌──────────▼──────────────────────┐
│  PostgreSQL Database            │
│  (8 tables, Port 5432)          │
│  - policy, claim, document      │
│  - extracted data, decisions    │
└─────────────────────────────────┘
```

## Technical Specifications

- **Backend**: Java 21, Spring Boot 3.2, Spring Data JPA, Maven 3.9
- **Frontend**: React 18, Vite 4, React Router 6, Axios
- **Database**: PostgreSQL 15, HikariCP connection pooling
- **Build**: Maven for backend, npm for frontend
- **Containerization**: Docker & Docker Compose
- **Documentation**: OpenAPI 3.0 (Swagger)

## Project Statistics

- **Total Project Size**: ~15 MB (after building)
- **Database**: 8 tables, 15+ indexes
- **Backend Dependencies**: 20+ libraries
- **Frontend Dependencies**: 4 core libraries
- **Docker Images**: 3 (PostgreSQL, Backend, Frontend)

## Support

For questions about Phase 1:
1. Review this document
2. Check the main README.md
3. Reference 05-DEVELOPMENT-PLAN.md Phase 1 section
4. Check backend/database/schema.sql for schema details

---

**Phase 1 Status**: ✅ **COMPLETE**
**Next Phase**: Phase 2 - Database & Entity Implementation (3 days)
**Estimated Project Duration**: 49 days (8-12 weeks)

