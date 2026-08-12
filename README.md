# TPA Insurance Claim Processing System

## Project Overview

A complete enterprise-grade web application for **Third Party Administrator (TPA) Insurance Claim Processing**. This system enables insurance agents to upload claim documents, automatically extract data using OCR, apply intelligent validation rules, and generate automated claim decisions with full audit trails.

**Current Status**: ✅ **Runnable implementation** - backend and frontend build successfully
**Implementation Phase**: Core claim processing, REST APIs, PDF reports, and dashboard complete

---

## 🎯 System Objectives

1. ✅ Automate insurance claim processing with OCR
2. ✅ Apply 10 mandatory validation rules consistently
3. ✅ Generate deterministic claim decisions (APPROVED / REJECTED / NEEDS_MANUAL_REVIEW)
4. ✅ Maintain complete audit trail of all decisions
5. ✅ Provide user-friendly dashboard for claim management
6. ✅ Export professional PDF claim decision reports
7. ✅ Store data in both relational (PostgreSQL) and JSON formats
8. ✅ Support both native and scanned PDF documents

---

## 📋 Key Features

### Claim Processing
- **Automatic Document Upload**: Upload exactly 2 required documents
  - Document 1: Claim Form (PDF/JPG/PNG)
  - Document 2: Combined Hospital PDF (containing Discharge Summary + Final Bill)
  
- **OCR Processing**: Supports both native and scanned PDFs
  - Apache PDFBox for text extraction
  - Tesseract OCR for scanned documents
  
- **Intelligent Data Extraction**:
  - Claim form extraction (11 fields)
  - Discharge summary extraction (5 fields)
  - Hospital bill extraction (5 fields)
  - Automatic field normalization

### Rule Engine (10 Mandatory Rules)
1. Claim Form Missing → REJECTED
2. Combined Document Missing → REJECTED
3. Policy Inactive on Admission Date → REJECTED
4. Policy Number Missing → NEEDS_MANUAL_REVIEW
5. Patient Name Mismatch → NEEDS_MANUAL_REVIEW
6. Hospital Name Mismatch → NEEDS_MANUAL_REVIEW
7. Date Mismatch → NEEDS_MANUAL_REVIEW
8. Claimed Amount > Total Bill → NEEDS_MANUAL_REVIEW
9. High Claim Amount (> ₹50,000) → NEEDS_MANUAL_REVIEW
10. Possible Duplicate Claim → NEEDS_MANUAL_REVIEW

### Dashboard & Management
- Summary cards (Total, Approved, Rejected, Manual Review)
- Searchable claims table with pagination
- Filter by status (All, Approved, Rejected, Manual Review)
- Search by Claim ID or Policy Number
- Complete claim details view with rule analysis
- PDF export of claim decision reports

### Enterprise Design
- Professional navy and coral color scheme
- Responsive design (desktop, tablet, mobile)
- Enterprise navigation and layout
- Clean, organized information presentation

---

## 🏗️ Technology Stack

### Backend
- **Java** - JDK 21+
- **Spring Boot** 3.2+ with Spring Web MVC
- **Spring Data JPA** with Hibernate ORM
- **PostgreSQL** 13+
- **Apache PDFBox** - PDF text extraction and generation
- **Tesseract OCR** - Scanned document processing
- **JUnit 5** - Unit testing
- **Mockito** - Mocking framework
- **Swagger/OpenAPI** - API documentation

### Frontend
- **React** 18+
- **Vite** - Build tool
- **React Router** - Navigation
- **Axios** - HTTP client
- **CSS** - Responsive styling

### Database
- **PostgreSQL** 13+ (8 tables, fully normalized)
- **JSONB** - Complete claim JSON storage
- **Strategic Indexing** - Performance optimization

### DevOps
- **Docker** - Containerization
- **Docker Compose** - Multi-container orchestration
- **Maven** - Java build automation
- **npm** - JavaScript package management

---

## 📁 Design Documentation

This project includes **comprehensive design documentation** to guide implementation:

### 1. **01-PROJECT-UNDERSTANDING.md** ⭐ START HERE
   - Complete business requirements
   - Detailed use cases
   - Business workflows
   - All constraints and assumptions
   - **Read First** to understand what we're building

### 2. **02-LOW-LEVEL-DESIGN.md**
   - System architecture diagrams
   - Component hierarchies
   - Sequence diagrams
   - Class diagrams
   - Data extraction strategies
   - OCR processing flow
   - Decision engine logic flow

### 3. **03-DATABASE-DESIGN.md**
   - Complete PostgreSQL schema (8 tables)
   - Entity relationships (ER diagram)
   - Column specifications and constraints
   - Indexing strategy
   - Performance optimization
   - JSONB structure examples

### 4. **04-API-DESIGN.md**
   - Complete REST API specification
   - Request/response examples
   - Error handling standards
   - Status codes and error codes
   - Pagination and search examples
   - Swagger/OpenAPI configuration

### 5. **05-DEVELOPMENT-PLAN.md** ⭐ IMPLEMENTATION ROADMAP
   - 16 detailed implementation phases
   - Deliverables for each phase
   - Code examples and patterns
   - Checkpoint validation criteria
   - Timeline estimates
   - Quality gates

### 6. **06-ARCHITECTURE-SUMMARY.md**
   - Integration of all design documents
   - Architecture layers overview
   - Data flow diagrams
   - Rule engine architecture
   - Error handling strategy
   - Deployment architecture
   - Key decisions and rationale

---

## 🚀 Quick Start (for Implementation)

### Prerequisites
- Java 21 or higher
- Maven 3.8+
- Node.js 18+ and npm
- PostgreSQL 13+
- Docker and Docker Compose (optional, for containerization)

### Run the backend

```bash
cd backend
mvn test
```

For local Spring Boot execution against the Docker database, use PowerShell:

```powershell
$env:DB_HOST="127.0.0.1"
$env:DB_PORT="55433"
$env:DB_NAME="tpa_claim"
$env:DB_USER="postgres"
$env:DB_PASSWORD="postgres"
$env:SERVER_PORT="8082"
mvn spring-boot:run
```

The API runs on `http://localhost:8082` when using Docker Compose. Swagger UI is available at
`http://localhost:8082/swagger-ui.html`.

### Run the frontend

```bash
cd frontend
npm install
npm run dev
```

The dashboard runs on `http://localhost:5173` and proxies `/api` to the backend.

### Implemented endpoints

- `GET /api/dashboard/summary`
- `GET /api/claims?search=&page=&size=`
- `GET /api/claims/{claimId}`
- `POST /api/claims/{claimId}/evaluate`
- `GET /api/claims/{claimId}/report`
- `POST /api/claims/{claimId}/documents/{documentId}/process`

The document processing endpoint extracts native PDF text with PDFBox and falls back to Tesseract for scanned PDFs and image files. It persists normalized claim-form, discharge-summary, and hospital-bill fields before evaluation.

### Phase 1: Environment Setup

1. **Backend Project**:
   ```bash
   # Create Maven project structure
   mvn archetype:generate -DgroupId=com.tpa -DartifactId=tpa-claim-processing
   # Configure Spring Boot 3.x with all dependencies
   # See 05-DEVELOPMENT-PLAN.md Phase 1.2 for exact pom.xml
   ```

2. **Frontend Project**:
   ```bash
   npm create vite@latest tpa-frontend -- --template react
   cd tpa-frontend
   npm install react-router-dom axios
   ```

3. **Database**:
   ```bash
   # Create PostgreSQL database
   createdb tpa_claim
   # Run schema from 03-DATABASE-DESIGN.md
   psql tpa_claim < schema.sql
   ```

4. **Docker**:
   ```bash
   docker compose up --build
   # Starts PostgreSQL, backend (8080), frontend (80)
   ```

### Full Implementation Path
Follow **05-DEVELOPMENT-PLAN.md** for 16 structured phases:
1. Environment Setup (2 days)
2. Database Implementation (3 days)
3. Enums & DTOs (1 day)
4. Utilities & Normalization (3 days)
5. Exception Handling (2 days)
6. OCR & Document Processing (4 days)
7. Data Extraction (4 days)
8. Rule Engine (5 days)
9. Decision Engine (2 days)
10. Claim Service (4 days)
11. REST Controllers (3 days)
12. PDF Generation (3 days)
13. Frontend Implementation (5 days)
14. Comprehensive Testing (4 days)
15. Docker & Deployment (2 days)
16. Documentation & Finalization (3 days)

**Total Estimated Duration**: 8-12 weeks

---

## 📊 Architecture Overview

```
┌─────────────────────────────────────────────────────────┐
│              React Frontend (Vite)                      │
│  Dashboard | Create Claim | Claim Details | PDF Export │
└───────────────────┬─────────────────────────────────────┘
                    │ HTTP REST API
┌───────────────────▼─────────────────────────────────────┐
│          Spring Boot REST Controllers (8080)           │
│  POST /api/claims  GET /api/claims  GET /api/dashboard │
└───────────────────┬─────────────────────────────────────┘
                    │ Service Layer
┌───────────────────▼─────────────────────────────────────┐
│           Business Logic Services                      │
│  ├─ ClaimService (orchestration)                       │
│  ├─ OCRService (text extraction)                       │
│  ├─ ExtractionService (structured data)                │
│  ├─ RuleEngineService (10 rules)                       │
│  ├─ DecisionService (priority logic)                   │
│  ├─ PdfService (report generation)                     │
│  └─ DashboardService (search/filter)                   │
└───────────────────┬─────────────────────────────────────┘
                    │ Data Layer
┌───────────────────▼─────────────────────────────────────┐
│  Spring Data JPA Repositories (Hibernate ORM)          │
│  ├─ ClaimRepository          ├─ DocumentRepository     │
│  ├─ PolicyRepository         ├─ RuleResultRepository   │
│  └─ ClaimDecisionRepository  └─ (4 more)               │
└───────────────────┬─────────────────────────────────────┘
                    │ JDBC
┌───────────────────▼─────────────────────────────────────┐
│         PostgreSQL Database (5432)                     │
│  8 Tables: claim, document, policy, extracted data,    │
│  decisions, rule results, archive, audit logs          │
└─────────────────────────────────────────────────────────┘
```

---

## 🗂️ Project Structure (After Implementation)

```
tpa-claim-processing-system/
├── backend/                          # Spring Boot application
│   ├── pom.xml                       # Maven dependencies
│   ├── src/main/java/com/tpa/claim/
│   │   ├── controller/               # REST endpoints
│   │   ├── service/                  # Business logic
│   │   ├── repository/               # Database access
│   │   ├── entity/                   # JPA entities
│   │   ├── dto/                      # Request/Response DTOs
│   │   ├── rule/                     # 10 rule implementations
│   │   ├── exception/                # Custom exceptions
│   │   ├── config/                   # Spring configuration
│   │   ├── util/                     # Utilities
│   │   ├── enums/                    # Enumerations
│   │   └── Application.java          # Boot main class
│   ├── src/test/java/                # Unit & integration tests
│   └── src/main/resources/           # application.yml, migrations
│
├── frontend/                         # React + Vite application
│   ├── package.json                  # npm dependencies
│   ├── vite.config.js                # Vite configuration
│   ├── src/
│   │   ├── components/               # Reusable components
│   │   ├── pages/                    # Page components
│   │   ├── services/                 # API services
│   │   ├── hooks/                    # React hooks
│   │   ├── utils/                    # Utilities
│   │   ├── types/                    # TypeScript types
│   │   ├── assets/                   # Images, colors
│   │   └── App.jsx                   # Root component
│   └── public/                       # Static files
│
├── database/                         # Database scripts
│   ├── schema.sql                    # Complete schema
│   ├── data.sql                      # Sample data
│   └── indexes.sql                   # Performance indexes
│
├── docker/                           # Container configuration
│   ├── Dockerfile.backend            # Backend image
│   ├── Dockerfile.frontend           # Frontend image
│   └── docker-compose.yml            # Multi-container config
│
├── docs/                             # Documentation
│   ├── 01-PROJECT-UNDERSTANDING.md   # Requirements
│   ├── 02-LOW-LEVEL-DESIGN.md        # Architecture
│   ├── 03-DATABASE-DESIGN.md         # Schema
│   ├── 04-API-DESIGN.md              # REST API
│   ├── 05-DEVELOPMENT-PLAN.md        # Implementation
│   └── 06-ARCHITECTURE-SUMMARY.md    # Integration
│
├── sample-documents/                 # Example claim documents
├── sample-json/                      # Example JSON outputs
└── README.md                         # This file
```

---

## 🔄 Example Workflow

### 1. User Creates Claim
```
Agent opens http://localhost → Dashboard
Clicks "Create New Claim"
Uploads Claim Form (PDF)
Uploads Combined Hospital PDF (contains discharge + bill)
System processes automatically
```

### 2. System Processing (Automatic)
```
✓ Validate documents (2 files, PDF, not corrupt)
✓ Generate unique Claim ID (CLM-2026-000001)
✓ Extract text via OCR
✓ Parse structured data (11 + 5 + 5 fields)
✓ Normalize all names and dates
✓ Evaluate 10 rules
✓ Apply decision priority
✓ Store results in PostgreSQL + JSON
✓ Return response to user
```

### 3. User Views Results
```
Dashboard shows new claim
Claim status: APPROVED / REJECTED / NEEDS_MANUAL_REVIEW
Click "View Details" to see:
  - Extracted information
  - Rule evaluation (pass/fail for each rule)
  - Final decision with reason
  - PDF export option
```

### 4. Export Decision Report
```
Click "Export PDF"
Backend generates professional report containing:
  - All claim information
  - Rule analysis (all 10 rules)
  - Final decision
  - System timestamp
PDF downloads to user's computer
```

---

## ✅ Completeness Checklist

Before claiming the project is complete, verify:

### Functional Requirements
- [ ] Unique Claim ID generation (CLM-YYYY-XXXXXX format)
- [ ] Exactly 2 documents per claim (enforced)
- [ ] Claim form extraction (11 fields)
- [ ] Discharge summary extraction (5 fields)
- [ ] Hospital bill extraction (5 fields)
- [ ] OCR support (native PDFs and scanned documents)
- [ ] All 10 rules implemented and tested
- [ ] Rule results stored for audit trail
- [ ] Decision priority enforced (REJECTED > MANUAL > APPROVED)
- [ ] PostgreSQL storage (8 tables)
- [ ] JSON storage (complete claim representation)
- [ ] Dashboard (summary, table, search, filter)
- [ ] PDF export with rule analysis
- [ ] All endpoints working per API spec

### Non-Functional Requirements
- [ ] Unit test coverage > 80%
- [ ] All integration tests passing
- [ ] Swagger documentation generated
- [ ] Database schema optimized with indexes
- [ ] Error handling comprehensive
- [ ] No hardcoded secrets
- [ ] Input validation on all fields
- [ ] Docker builds and runs successfully
- [ ] Frontend responsive (desktop/tablet/mobile)
- [ ] API response time acceptable

---

## 📞 Support & Questions

### During Implementation
1. **Requirement questions** → 01-PROJECT-UNDERSTANDING.md
2. **Architecture questions** → 02-LOW-LEVEL-DESIGN.md
3. **Database questions** → 03-DATABASE-DESIGN.md
4. **API questions** → 04-API-DESIGN.md
5. **Timeline questions** → 05-DEVELOPMENT-PLAN.md
6. **Integration questions** → 06-ARCHITECTURE-SUMMARY.md

### Common Issues

**Q: Why exactly 2 documents?**
A: Reflects real-world claim documents. One form, one hospital file. Simpler UX.

**Q: How is OCR quality handled?**
A: Manual review rule. If any field is uncertain, it goes to manual review.

**Q: Can rules be modified?**
A: Yes, but all 10 rules are mandatory. New rules can be added via Strategy Pattern.

**Q: What if Tesseract is unavailable?**
A: Handled gracefully with error logging. Docker image includes Tesseract.

**Q: How is decision priority enforced?**
A: DecisionService applies logic: REJECTED > NEEDS_MANUAL_REVIEW > APPROVED

---

## 🎓 Learning Path

1. **Start Here**: Read 01-PROJECT-UNDERSTANDING.md (1 hour)
2. **Understand Design**: Read 02-LOW-LEVEL-DESIGN.md (2 hours)
3. **Know the Database**: Read 03-DATABASE-DESIGN.md (1 hour)
4. **Understand APIs**: Read 04-API-DESIGN.md (1 hour)
5. **Plan Implementation**: Read 05-DEVELOPMENT-PLAN.md (1 hour)
6. **See Integration**: Read 06-ARCHITECTURE-SUMMARY.md (30 min)
7. **Start Coding**: Begin Phase 1 of 05-DEVELOPMENT-PLAN.md

**Total Prep Time**: ~6-7 hours

---

## 🎯 Phases Overview

| Phase | Name | Duration | Dependency |
|-------|------|----------|-----------|
| 1 | Environment Setup | 2 days | None |
| 2 | Database | 3 days | Phase 1 |
| 3 | Enums & DTOs | 1 day | Phase 2 |
| 4 | Utilities | 3 days | Phase 3 |
| 5 | Exception Handling | 2 days | Phase 3 |
| 6 | OCR Processing | 4 days | Phase 5 |
| 7 | Data Extraction | 4 days | Phase 6 |
| 8 | Rule Engine | 5 days | Phase 7 |
| 9 | Decision Engine | 2 days | Phase 8 |
| 10 | Claim Service | 4 days | Phase 9 |
| 11 | REST Controllers | 3 days | Phase 10 |
| 12 | PDF Service | 3 days | Phase 11 |
| 13 | Frontend | 5 days | Phase 11 |
| 14 | Testing | 4 days | Phase 13 |
| 15 | Docker | 2 days | Phase 14 |
| 16 | Documentation | 3 days | Phase 15 |

---

## 🚦 Status

- ✅ Requirements Analyzed
- ✅ Architecture Designed
- ✅ Database Designed
- ✅ APIs Specified
- ✅ Development Plan Created
- ✅ Documentation Complete
- ⏳ **Implementation Ready**

---

## 📄 License

This project is provided as an educational and enterprise implementation reference.

---

## 🙌 Getting Started

**Next Step**: Open `01-PROJECT-UNDERSTANDING.md` and begin reading the complete requirements.

**After Understanding**: Follow `05-DEVELOPMENT-PLAN.md` Phase 1 to start implementation.

---

**Project Version**: 1.0 Design Complete
**Last Updated**: 2026-08-11
**Status**: Ready for Implementation Phase

"# TPAPROJECT" 
