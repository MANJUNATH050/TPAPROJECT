# TPA INSURANCE CLAIM PROCESSING SYSTEM
## ARCHITECTURE & DESIGN SUMMARY

---

## EXECUTIVE SUMMARY

This document provides a comprehensive overview of the TPA Insurance Claim Processing System, integrating all design documents into a cohesive system architecture.

---

## SYSTEM AT A GLANCE

### What This System Does
A web application that enables TPA insurance agents to:
1. Upload exactly 2 insurance claim documents (Claim Form + Combined Hospital PDF)
2. Automatically extract data using OCR technology
3. Apply 10 mandatory validation rules
4. Generate automatic claim decisions (APPROVED / REJECTED / NEEDS_MANUAL_REVIEW)
5. Store complete claim data in PostgreSQL and JSON
6. Search and manage claims via professional dashboard
7. Export claim decision reports as PDF

### Key Differentiators
- **OCR-Driven**: Supports both native and scanned PDFs
- **Rule-Based**: Deterministic, auditable decision logic
- **Complete Audit Trail**: All rule evaluations and decisions stored
- **Enterprise Design**: Professional, responsive UI
- **Cloud-Ready**: Docker containerized, stateless backend

---

## ARCHITECTURE LAYERS

### 1. PRESENTATION LAYER (React Frontend)
**Technology**: React 18, Vite, TypeScript/JavaScript
**Responsibilities**:
- User interface for claim management
- Document upload interface
- Dashboard with search/filter
- Claim details viewing
- PDF export triggering

**Key Components**:
- Dashboard (summary cards, claim table)
- CreateClaim (2-document upload)
- ClaimDetails (complete claim view, rule analysis, PDF button)
- Reusable UI components (buttons, forms, tables)

**Communication**: REST API via Axios

---

### 2. API LAYER (REST Endpoints)
**Technology**: Spring Boot 3, Spring Web MVC
**Responsibilities**:
- HTTP endpoints for all operations
- Request validation
- Response serialization
- Error handling
- API documentation (Swagger/OpenAPI)

**Key Endpoints**:
```
POST   /api/claims                 - Create claim
GET    /api/claims                 - Search/filter claims
GET    /api/claims/{claimId}       - Get claim details
GET    /api/claims/{claimId}/pdf   - Export PDF
GET    /api/dashboard              - Dashboard summary
```

---

### 3. SERVICE LAYER (Business Logic)
**Technology**: Spring Service classes, Strategy Pattern for rules
**Responsibilities**:
- Orchestrate business workflows
- Coordinate between services
- Apply business rules
- Transaction management

**Key Services**:
- `ClaimService`: Main orchestrator (creates → OCR → extract → rule → decision)
- `OCRService`: Document processing
- `ExtractionService`: Structured data extraction
- `RuleEngineService`: Evaluate all 10 rules
- `DecisionService`: Apply priority logic
- `PdfService`: Generate decision reports
- `DashboardService`: Search and aggregation

---

### 4. DATA ACCESS LAYER (Spring Data JPA)
**Technology**: Spring Data JPA, Hibernate ORM
**Repositories**:
- ClaimRepository
- DocumentRepository
- PolicyRepository
- ClaimFormDataRepository
- DischargeSummaryRepository
- HospitalBillRepository
- ClaimDecisionRepository
- RuleResultRepository

**Responsibilities**:
- Database CRUD operations
- Custom query methods
- Transaction demarcation
- Database constraints enforcement

---

### 5. DATABASE LAYER (PostgreSQL)
**Tables** (8 total):
1. `policy` - Insurance policies
2. `claim` - Main claim records
3. `document` - Uploaded documents
4. `claim_form_data` - Extracted claim form data
5. `discharge_summary` - Extracted discharge summary
6. `hospital_bill` - Extracted hospital bill
7. `claim_decision` - Final decisions
8. `rule_result` - Rule evaluation results

**Characteristics**:
- Normalized relational schema
- Referential integrity via foreign keys
- Comprehensive indexing for performance
- JSONB column for complete claim representation
- Audit timestamps on all tables

---

## DATA FLOW

### Claim Creation & Processing Flow

```
User uploads 2 documents
         ↓
[API Controller]
         ↓
Validate documents
Generate Claim ID
         ↓
[Document Service]
Store documents to filesystem
         ↓
[OCR Service]
Extract text (PDF or Tesseract)
         ↓
[Extraction Service]
Parse text → Structured data
Normalize values
         ↓
[Rule Engine Service]
Evaluate all 10 rules (Strategy Pattern)
         ↓
[Decision Service]
Apply priority logic (REJECTED > MANUAL > APPROVED)
         ↓
[Claim Service]
Build JSON representation
Store in PostgreSQL
Store in JSONB column
         ↓
Return response to user
```

---

## RULE ENGINE ARCHITECTURE

### Pattern: Strategy Pattern

Each rule is independently implementable and testable:

```java
interface ClaimRule {
    String getRuleId()
    String getRuleName()
    RuleResult evaluate(ClaimContext context)
}
```

### 10 Rules

| # | Rule | Trigger | Outcome |
|---|------|---------|---------|
| 1 | Claim Form Missing | No claim form document | REJECTED |
| 2 | Combined Document Missing | No hospital PDF | REJECTED |
| 3 | Policy Inactive | Policy not active on admission date | REJECTED |
| 4 | Policy Number Missing | Empty policy number field | NEEDS_MANUAL_REVIEW |
| 5 | Patient Name Mismatch | Patient name differs across docs | NEEDS_MANUAL_REVIEW |
| 6 | Hospital Name Mismatch | Hospital name differs across docs | NEEDS_MANUAL_REVIEW |
| 7 | Date Mismatch | Dates differ across docs | NEEDS_MANUAL_REVIEW |
| 8 | Claimed > Bill | Claimed amount exceeds bill | NEEDS_MANUAL_REVIEW |
| 9 | High Amount | Claimed > ₹50,000 (configurable) | NEEDS_MANUAL_REVIEW |
| 10 | Duplicate Claim | Same policy/patient/hospital/date | NEEDS_MANUAL_REVIEW |

### Decision Priority

```
IF any rule is REJECTED:
    Decision = REJECTED
ELSE IF any rule is NEEDS_MANUAL_REVIEW:
    Decision = NEEDS_MANUAL_REVIEW
ELSE:
    Decision = APPROVED
```

---

## OCR ARCHITECTURE

### Abstraction Layer Pattern

```
OCRProcessor (interface)
├── PDFTextExtractor (Apache PDFBox native text)
└── TesseractOCRProcessor (Tesseract for images)
```

### Processing Flow

```
PDF File
    ↓
Has extractable text?
    ├── YES → PDFBox extraction
    └── NO  → Render to images → Tesseract OCR
    ↓
Extracted Text
    ↓
Store raw text in Document entity (audit trail)
    ↓
Pass to Extraction Service
```

---

## DATA EXTRACTION ARCHITECTURE

### Extractor Pattern

```
DocumentExtractor<T> (interface)
├── ClaimFormExtractor → ClaimFormData
├── DischargeSummaryExtractor → DischargeSummary
└── HospitalBillExtractor → HospitalBill
```

### Extracted Fields

**Claim Form** (11 fields):
- Policy Number, Policy ID, Customer Name, Carrier Name, Policy Name
- Patient Name, Hospital Name, Admission Date, Discharge Date
- Claimed Amount, Claim Type

**Discharge Summary** (5 fields):
- Patient Name, Hospital Name, Admission Date, Discharge Date, Diagnosis

**Hospital Bill** (5 fields):
- Patient Name, Hospital Name, Bill Number, Bill Date, Total Bill Amount

### Normalization
- All names and hospital names stored in normalized form
- Dates parsed from multiple formats
- Amounts parsed with currency symbols, commas
- Text case standardized to lowercase for comparison

---

## DATABASE SCHEMA HIGHLIGHTS

### Primary Relationships

```
Policy 1 ──→ * Claim
           1 ──→ * Document
           1 ──→ 1 ClaimFormData
           1 ──→ 1 DischargeSummary
           1 ──→ 1 HospitalBill
           1 ──→ 1 ClaimDecision
           1 ──→ * RuleResult (10 total per claim)
```

### Key Indexes (Performance)
- claim.claim_id (unique)
- claim.status (filtering)
- policy.policy_number (search)
- claim_form_data.patient_name_normalized (duplicate detection)
- claim_form_data.admission_date (duplicate detection)

### JSONB Storage
Complete claim representation for:
- Quick API responses
- Historical audit trail
- Dashboard caching potential

---

## API DESIGN

### Multipart Upload
```
POST /api/claims
  - claimForm (file)
  - combinedDocument (file)
```

### Search & Filter
```
GET /api/claims
  ?claimId=CLM-2026
  &status=APPROVED
  &page=1
  &size=10
```

### Complete Claim Details
```
GET /api/claims/{claimId}
  Returns:
  - Claim info (policy, dates, amounts)
  - Discharge summary
  - Hospital bill
  - All 10 rule results (pass/fail/reason)
  - Final decision (status, triggered rules, reason)
  - Documents metadata
```

### PDF Export
```
GET /api/claims/{claimId}/pdf
  Returns: PDF binary stream
  Content includes:
  - All claim information
  - Rule evaluation table
  - Final decision with rationale
```

---

## ERROR HANDLING STRATEGY

### Global Exception Handler
- Centralized exception handling via @ControllerAdvice
- Consistent error response format
- Proper HTTP status codes (400, 404, 422, 500)
- Detailed error messages and error codes

### Error Categories
- **Validation Errors** (400): File type, size, format
- **Not Found Errors** (404): Claim doesn't exist
- **Processing Errors** (500): OCR failure, database error
- **Business Logic Errors** (422): Duplicate claim, invalid state

---

## SECURITY CONSIDERATIONS

### Data Protection
- No hardcoded credentials (environment variables)
- Input validation on all endpoints
- File upload validation (type, size, content)
- CORS configured for frontend domain

### Audit Trail
- All rule evaluations stored
- All decisions with reasons
- Document processing status tracked
- Timestamps on all transactions

### Future Enhancements (Phase 2)
- JWT authentication
- Role-based access control
- HIPAA encryption (if PII included)
- Rate limiting

---

## TESTING STRATEGY

### Unit Testing (Phase 14)
- **Target**: > 80% code coverage
- **Focus**:
  - Each rule independently tested
  - Normalization utilities tested
  - Date/amount parsing tested
  - Decision engine priority logic tested

### Integration Testing
- **End-to-End Workflows**:
  - Valid claim → APPROVED
  - Missing document → REJECTED
  - Patient mismatch → NEEDS_MANUAL_REVIEW
  - Multiple rules → Priority honored

- **API Testing**:
  - Document upload
  - Claim search and filter
  - Claim details retrieval
  - PDF generation

### Regression Testing
- Sample claims across all decision types
- Edge cases (max amounts, future dates, etc.)
- Database transaction rollback on error

---

## DEPLOYMENT ARCHITECTURE

### Docker Containers (3 services)

**PostgreSQL**
- Image: postgres:15-alpine
- Port: 5432
- Volume: postgres_data (persistent)
- Initialization: schema.sql, data.sql

**Backend (Spring Boot)**
- Image: Java 21 + Spring Boot application
- Port: 8080
- Environment: DB connection, Tesseract path
- Depends: PostgreSQL health check
- Health check: /actuator/health

**Frontend (React + Nginx)**
- Image: Node build stage + Nginx runtime
- Port: 80
- Environment: API base URL
- Proxy: /api/* → backend:8080

### Container Orchestration
```bash
docker compose up --build
# Starts all 3 services with networking
# Database initialized automatically
# Application accessible at http://localhost
```

---

## PERFORMANCE OPTIMIZATION

### Database
- Indexes on frequently queried columns
- Composite index for duplicate detection
- Connection pooling (HikariCP)
- Pagination for large result sets (default 10, max 100)

### Backend
- Stateless services (horizontal scaling ready)
- Caching layer candidates (dashboard summary)
- Async PDF generation (future enhancement)

### Frontend
- Code splitting with Vite
- Lazy loading of routes
- Component memoization
- Responsive image handling

---

## SCALABILITY CONSIDERATIONS

### Horizontal Scaling
- **Backend**: Stateless services, multiple Spring Boot instances
- **Database**: Read replicas for queries, write to primary
- **Frontend**: Static files served via CDN

### Vertical Scaling
- **Database Connection Pool**: Tunable
- **Backend Heap Size**: Configurable
- **PDF Generation**: Async queue (future)

### Performance Metrics to Monitor
- API response time (target < 1s)
- PDF generation time (target < 5s)
- Database query time (with proper indexes)
- OCR processing time (depends on document quality)

---

## REQUIREMENTS TRACEABILITY

### Example Trace
```
Requirement: "All 10 mandatory rules must be implemented"
  ↓
Design: Strategy Pattern with ClaimRule interface
  ↓
Implementation: 10 rule classes + ClaimRuleEngine
  ↓
Testing: Rule01Test through Rule10Test (100+ test cases)
  ↓
Verification: Integration tests validate priority logic
  ↓
Audit: Compliance report documents evidence
```

---

## DEVELOPMENT WORKFLOW

### Pre-Implementation
1. ✅ Analyze requirements (PROJECT UNDERSTANDING)
2. ✅ Design architecture (LOW-LEVEL DESIGN)
3. ✅ Design database (DATABASE DESIGN)
4. ✅ Specify APIs (API DESIGN)
5. ✅ Create plan (DEVELOPMENT PLAN)
6. ✅ Understand architecture (THIS DOCUMENT)

### During Implementation
- Follow 16-phase plan
- Maintain alignment with design documents
- Document deviations and decisions
- Validate each checkpoint before proceeding
- Keep tests in sync with code

### Post-Implementation
- Final requirement audit
- Compliance report
- Performance testing
- Security review
- Production deployment

---

## KEY DECISIONS & RATIONALE

### 1. Strategy Pattern for Rules
**Decision**: Use Strategy Pattern instead of if-else chains
**Rationale**: 
- Each rule independently testable
- Easy to add/remove rules
- Supports dynamic rule loading
- Follows SOLID principles (Open/Closed)

### 2. Single Combined Hospital PDF
**Decision**: Exactly 2 documents (not 3)
**Rationale**:
- Simpler user experience
- One upload interaction
- Reflects real-world document handling
- Reduces data duplication

### 3. JSONB Storage in PostgreSQL
**Decision**: Store complete claim JSON in database
**Rationale**:
- Complete audit trail
- Fast API responses
- Historical snapshots
- Supports future analytics

### 4. Normalization Utilities
**Decision**: Separate normalization from comparison logic
**Rationale**:
- Consistent matching across rules
- Reusable across extractors
- Testable independently
- Easier to enhance

### 5. Global Exception Handler
**Decision**: Centralized exception handling
**Rationale**:
- Consistent error responses
- Proper HTTP status codes
- Reduced boilerplate
- Easier maintenance

---

## RISK MITIGATION

| Risk | Probability | Impact | Mitigation |
|------|-------------|--------|-----------|
| OCR accuracy | Medium | High | Manual review rule, audit trail |
| Tesseract unavailable | Low | High | Docker containerization, error handling |
| Database performance | Low | Medium | Proper indexing, query optimization |
| PDF generation errors | Low | Medium | Error handling, fallback options |
| Rule logic errors | Medium | High | Comprehensive unit testing (100+ cases) |

---

## SUCCESS CRITERIA

✅ **Functional Completeness**
- All 10 rules implemented and tested
- OCR working for both native and scanned PDFs
- Dashboard fully functional
- PDF export working

✅ **Code Quality**
- Unit test coverage > 80%
- All integration tests passing
- No critical bugs
- SOLID principles followed

✅ **Deployment**
- Docker containers working
- docker compose up --build succeeds
- All services healthy

✅ **Documentation**
- API documentation complete (Swagger)
- Architecture documented
- Setup guide provided
- Requirement compliance verified

---

## NEXT STEPS

1. **Review This Document**: Ensure complete understanding
2. **Reference Design Documents**: As you implement each phase
3. **Start PHASE 1**: Environment Setup
4. **Follow Development Plan**: Phase by phase with checkpoints
5. **Validate Each Phase**: Before proceeding to next

---

## DOCUMENT STRUCTURE

```
📁 TPA Insurance Claim Processing
├── 📄 01-PROJECT-UNDERSTANDING.md (THIS FOLDER)
│   └── Complete requirements analysis
├── 📄 02-LOW-LEVEL-DESIGN.md
│   └── Architecture diagrams and design specs
├── 📄 03-DATABASE-DESIGN.md
│   └── Complete schema with indexes
├── 📄 04-API-DESIGN.md
│   └── REST endpoint specifications
├── 📄 05-DEVELOPMENT-PLAN.md
│   └── 16-phase implementation roadmap
├── 📄 06-ARCHITECTURE-SUMMARY.md
│   └── This document (integration of all designs)
├── 📁 backend/ (Spring Boot project - to be created)
├── 📁 frontend/ (React project - to be created)
├── 📁 database/ (SQL scripts - to be created)
└── 📁 docker/ (Docker configs - to be created)
```

---

## GETTING HELP

When implementing:
1. **Architecture questions**: Refer to LOW-LEVEL-DESIGN.md
2. **Database questions**: Refer to DATABASE-DESIGN.md
3. **API questions**: Refer to API-DESIGN.md
4. **Timeline questions**: Refer to DEVELOPMENT-PLAN.md
5. **Requirement questions**: Refer to PROJECT-UNDERSTANDING.md

---

**READY TO IMPLEMENT**

The TPA Insurance Claim Processing System is fully designed and ready for implementation. Follow the 16-phase development plan to bring this system to life.

**Estimated Duration**: 8-12 weeks
**Team Size**: 1-2 developers
**Difficulty**: Moderate (requires full-stack knowledge)

Begin with PHASE 1 when ready.

