# TPA INSURANCE CLAIM PROCESSING SYSTEM

## PROJECT UNDERSTANDING

---

## 1. EXECUTIVE SUMMARY

The TPA (Third Party Administrator) Insurance Claim Processing System is an enterprise web application designed to automate and streamline insurance claim processing. The system enables employees to:

1. Create insurance claims with unique identifiers
2. Upload exactly two required documents (Claim Form + Combined Hospital PDF)
3. Automatically extract data using OCR for scanned documents
4. Convert extracted information into structured relational data
5. Apply 10 mandatory business validation rules
6. Automatically determine claim status (APPROVED / REJECTED / NEEDS_MANUAL_REVIEW)
7. Store complete claim representation in PostgreSQL and JSON format
8. Generate exportable PDF decision reports
9. Search and filter claims via enterprise dashboard
10. Provide transparent rule evaluation and decision audit trail

---

## 2. CORE BUSINESS OBJECTIVES

| # | Objective | Priority | Impact |
|---|-----------|----------|--------|
| 1 | Eliminate manual claim entry via OCR automation | Critical | Reduces data entry time by 70% |
| 2 | Ensure consistent claim validation via rule engine | Critical | Prevents invalid claim approvals |
| 3 | Provide transparent decision audit trail | High | Supports compliance and disputes |
| 4 | Enable quick claim dashboard search | High | Improves agent productivity |
| 5 | Generate standardized PDF reports | High | Professional documentation |
| 6 | Support duplicate claim detection | High | Prevents claim fraud |
| 7 | Enforce policy validation | Critical | Ensures policy validity |
| 8 | Support policy inactive scenarios | Critical | Rejects expired policy claims |

---

## 3. KEY ACTORS & PERSONAS

### Actor 1: TPA Insurance Agent/Employee
- **Role**: Primary system user
- **Responsibilities**: Create claims, upload documents, review claim status, export reports
- **Access Level**: Full access to claims management, dashboards, and PDF export
- **Frequency**: Daily usage
- **System Interaction**: Dashboard → Create Claim → Upload Documents → View Details → Export PDF

### Actor 2: TPA Administrator (Future)
- **Role**: System administration
- **Responsibilities**: Configure rules, manage policies, audit decisions
- **Access Level**: System configuration and reporting
- **Frequency**: Weekly/Monthly
- **Note**: Not in current scope but architecture must support future extensibility

### Actor 3: Hospital/Provider Systems (Future Integration)
- **Role**: External claim data source
- **Responsibilities**: Provide claim authorization, bill data
- **Access Level**: Limited API access
- **Note**: Not in current scope but architecture must prepare for API integration

---

## 4. FUNCTIONAL REQUIREMENTS BREAKDOWN

### 4.1 CLAIM MANAGEMENT

**Requirement**: Create Claim
- User initiates claim creation via `/claims/new` page
- System generates unique Claim ID in format: `CLM-YYYY-XXXXXX` (e.g., CLM-2026-000001)
- ID must be guaranteed unique across system lifetime
- Claim ID becomes reference for all downstream operations

**Requirement**: Upload Documents
- User uploads exactly TWO documents:
  1. **Document 1**: Claim Form (required, PDF)
  2. **Document 2**: Combined Hospital PDF (required, PDF)
     - Contains both Discharge Summary and Final Hospital Bill
- System validates:
  - File exists and not empty
  - Correct file type (PDF, optional: JPG/PNG)
  - File is readable and not corrupt
  - Exactly two documents submitted (not three, not one)
- System rejects with clear error if validation fails

**Requirement**: Process Claim
- Trigger post-upload automatic processing pipeline:
  1. Document validation
  2. OCR/Text extraction
  3. Structured data extraction
  4. Database persistence (PostgreSQL + JSON)
  5. Rule engine evaluation
  6. Decision generation
  7. UI status update with results

---

### 4.2 OCR & TEXT EXTRACTION

**Requirement**: Support Scanned Documents
- System must NOT assume PDFs contain selectable text
- Detect text extraction capability:
  - If PDF has extractable text → Use Apache PDFBox
  - If no extractable text → Render to images → Tesseract OCR
- Handle failures gracefully (corrupt PDF, empty PDF, OCR unavailable)

**Requirement**: Text Normalization
- Raw OCR text contains: extra spaces, case variations, line breaks, punctuation, currency symbols, date format variations
- Create reusable utilities:
  - Name normalization (e.g., "RAHUL KUMAR" → "rahul kumar")
  - Hospital name normalization
  - Date parsing (support multiple formats)
  - Currency/amount parsing (handle ₹, commas, decimals)
  - General text normalization (trim, lowercase, remove extra spaces)
- Store both raw extracted value and normalized value for audit trail

---

### 4.3 STRUCTURED DATA EXTRACTION

**Requirement**: Extract from Claim Form
Fields to extract:
- Policy Number
- Policy ID
- Customer Name
- Carrier Name
- Policy Name
- Patient Name
- Hospital Name
- Admission Date
- Discharge Date
- Claimed Amount
- Claim Type (CASHLESS or REIMBURSEMENT)

**Requirement**: Extract from Discharge Summary
Fields to extract:
- Patient Name
- Hospital Name
- Admission Date
- Discharge Date
- Diagnosis

**Requirement**: Extract from Final Hospital Bill
Fields to extract:
- Patient Name
- Hospital Name
- Bill Number
- Bill Date
- Total Bill Amount

**Requirement**: Extraction Strategy
- Create abstract `DocumentExtractor<T>` interface
- Implement:
  - `ClaimFormExtractor`
  - `DischargeSummaryExtractor`
  - `HospitalBillExtractor`
- Each extractor is independently testable and maintainable

---

### 4.4 DATA PERSISTENCE

**Requirement**: Relational Storage (PostgreSQL)
- Store extracted data in normalized relational schema
- Maintain referential integrity via foreign keys
- Support efficient querying and duplicate detection

**Requirement**: JSON Storage
- Store complete claim representation as JSON
- JSON structure includes:
  - claimId
  - claimForm (all extracted fields)
  - dischargeSummary (all extracted fields)
  - hospitalBill (all extracted fields)
  - decision (status, triggered rule IDs, reason)
- JSON enables complete audit trail and API serialization

**Requirement**: Policy Validation
- Store active policy details in database
- Must validate: Policy Number, Policy ID, Policy Name, Carrier Name
- Must support policy activation/expiration: Policy Start Date, Policy End Date, Policy Status (ACTIVE/INACTIVE)
- Enable comparison against Admission Date for RULE-03

---

## 5. RULE ENGINE REQUIREMENTS

### 5.1 MANDATORY VALIDATION RULES (10 TOTAL)

All 10 rules are **MANDATORY** and must be implemented exactly as specified.

#### RULE-01: Claim Form Missing
- **Condition**: No Claim Form document exists
- **Decision**: `REJECTED`
- **Reason**: Cannot process claim without foundational claim form

#### RULE-02: Combined Document Missing
- **Condition**: No Combined Hospital PDF exists
- **Decision**: `REJECTED`
- **Reason**: Cannot process claim without hospital documents

#### RULE-03: Policy Inactive on Admission Date
- **Condition**: Policy is not active on Admission Date
- **Validation**: Admission Date between Policy Start Date and Policy End Date
- **Decision**: `REJECTED`
- **Reason**: Policy was not active during hospital admission

#### RULE-04: Policy Number Missing
- **Condition**: Policy Number field is blank or missing
- **Decision**: `NEEDS_MANUAL_REVIEW`
- **Reason**: Cannot verify policy validity without policy number

#### RULE-05: Patient Name Mismatch
- **Condition**: Patient name differs across documents
- **Comparison**: Claim Form vs Discharge Summary vs Final Hospital Bill
- **Matching**: Use normalized names
- **Decision**: `NEEDS_MANUAL_REVIEW`
- **Reason**: Patient identity inconsistency across documents

#### RULE-06: Hospital Name Mismatch
- **Condition**: Hospital name differs across documents
- **Comparison**: Claim Form vs Discharge Summary vs Final Hospital Bill
- **Matching**: Use normalized names
- **Decision**: `NEEDS_MANUAL_REVIEW`
- **Reason**: Hospital identity inconsistency across documents

#### RULE-07: Admission/Discharge Date Mismatch
- **Condition**: Dates differ across documents
- **Comparison**: Claim Form Admission Date vs Discharge Summary Admission Date
- **Comparison**: Claim Form Discharge Date vs Discharge Summary Discharge Date
- **Decision**: `NEEDS_MANUAL_REVIEW`
- **Reason**: Date inconsistency across documents

#### RULE-08: Claimed Amount > Total Bill Amount
- **Condition**: Claimed Amount (from Claim Form) > Total Bill Amount (from Hospital Bill)
- **Decision**: `NEEDS_MANUAL_REVIEW`
- **Reason**: Cannot claim more than actual hospital bill amount

#### RULE-09: High Claim Amount
- **Condition**: Claimed Amount > ₹50,000
- **Threshold**: Configurable (default ₹50,000)
- **Decision**: `NEEDS_MANUAL_REVIEW`
- **Reason**: High-value claims require manual underwriter review

#### RULE-10: Possible Duplicate Claim
- **Condition**: Existing claim with same:
  - Policy Number
  - Patient Name (normalized)
  - Hospital Name (normalized)
  - Admission Date
- **Decision**: `NEEDS_MANUAL_REVIEW`
- **Reason**: Possible duplicate claim detected, manual review required

### 5.2 RULE EXECUTION & RESULT STORAGE

**Requirement**: All Rules Always Evaluated
- Every rule must be evaluated for every claim
- Store results for ALL rules, not just failed/triggered rules
- Support complete audit trail

**Requirement**: Rule Result Data Structure
- For each rule store:
  - `ruleId` (e.g., "RULE-05")
  - `ruleName` (e.g., "Patient Name Mismatch")
  - `passed` (boolean: rule validation passed)
  - `triggered` (boolean: rule violation occurred)
  - `outcome` (APPROVED / REJECTED / NEEDS_MANUAL_REVIEW)
  - `reason` (detailed explanation of result)
  - `evaluatedDate` (timestamp)

**Requirement**: Strategy Pattern Implementation
- Create `ClaimRule` interface for strategy pattern
- Create `ClaimContext` for passing claim data to rules
- Create `RuleResult` for storing rule evaluation results
- Create `ClaimRuleEngine` orchestrator
- Each rule implementation is independently testable
- Rules are composable and independent

---

## 6. DECISION ENGINE REQUIREMENTS

### 6.1 DECISION PRIORITY

**Requirement**: Final Status Determination
- Final status must be exactly ONE of:
  - `APPROVED` (all rules pass)
  - `REJECTED` (any rejection rule triggers)
  - `NEEDS_MANUAL_REVIEW` (any review rule triggers, but no rejection rules)

**Requirement**: Priority Hierarchy
```
REJECTED (highest priority)
  ↓
NEEDS_MANUAL_REVIEW
  ↓
APPROVED (lowest priority)
```

**Decision Logic**:
```
IF any rule outcome == REJECTED:
    Final Status = REJECTED
ELSE IF any rule outcome == NEEDS_MANUAL_REVIEW:
    Final Status = NEEDS_MANUAL_REVIEW
ELSE:
    Final Status = APPROVED
```

**Requirement**: Decision Storage
- Store:
  - `finalStatus` (APPROVED / REJECTED / NEEDS_MANUAL_REVIEW)
  - `triggeredRuleIds` (list of rule IDs that triggered)
  - `decisionReason` (comprehensive reason for decision)
  - `decisionDate` (timestamp)

---

## 7. DASHBOARD & SEARCH REQUIREMENTS

### 7.1 DASHBOARD OVERVIEW

**Requirement**: Summary Cards
- Display summary metrics:
  - Total Claims (lifetime count)
  - Approved (status = APPROVED)
  - Rejected (status = REJECTED)
  - Needs Manual Review (status = NEEDS_MANUAL_REVIEW)

### 7.2 CLAIMS TABLE

**Requirement**: Table Columns
1. Action (View, Export PDF buttons)
2. Claim ID
3. Policy Number
4. Customer Name
5. Carrier Name
6. Policy Name
7. Claim Created Date
8. Claim Processed Date
9. Status (visual badge: green/red/amber)
10. Reason (short text)

**Requirement**: Pagination
- Support configurable page size (default 10)
- Display current page info
- Support previous/next navigation

### 7.3 SEARCH & FILTER

**Requirement**: Search Capability
- Search by Claim ID (exact match or prefix)
- Search by Policy Number (exact match or prefix)

**Requirement**: Status Filter
- All (default)
- Approved
- Rejected
- Needs Manual Review

**Requirement**: Search/Filter UI
- Two search input fields (Claim ID, Policy Number)
- Status filter dropdown
- Search button
- Clear button (reset all filters)
- Enterprise-style compact layout

---

## 8. CLAIM DETAILS PAGE

**Requirement**: Complete Claim View
- Display all extracted data from claim, discharge summary, hospital bill
- Show all rule evaluation results with status and reason
- Show final decision with triggered rules and decision reason
- Provide PDF export button

**Requirement**: Information Sections
1. **Claim Information**: Policy Number, Policy ID, Customer Name, Carrier Name, Policy Name, Claim Type, Claimed Amount
2. **Patient/Hospital**: Patient Name, Hospital Name, Admission Date, Discharge Date
3. **Discharge Summary**: Patient Name, Hospital Name, Admission Date, Discharge Date, Diagnosis
4. **Hospital Bill**: Patient Name, Hospital Name, Bill Number, Bill Date, Total Bill Amount
5. **Rule Analysis**: Table with all 10 rules, status, and reasons
6. **Final Decision**: Status, Triggered Rule IDs, Decision Reason

---

## 9. PDF EXPORT REQUIREMENTS

**Requirement**: PDF Generation
- Backend must generate PDF (not just frontend HTML → PDF)
- Endpoint: `GET /api/claims/{claimId}/pdf`
- Return PDF file for download

**Requirement**: PDF Content
- Header: "TPA CLAIM DECISION REPORT"
- Claim ID (prominent)
- Policy details (Policy Number, Policy ID, Customer Name, Carrier Name, Policy Name)
- Patient/Hospital information (Patient Name, Hospital Name, Admission Date, Discharge Date)
- Claim Type and Claimed Amount
- Discharge Summary (all fields)
- Hospital Bill (all fields)
- Rule Analysis (all 10 rules with status, pass/trigger, reason)
- Final Analysis (APPROVED / REJECTED / NEEDS_MANUAL_REVIEW with detailed reason)
- Footer: "Generated by TPA Claim Processing System"

---

## 10. VALIDATION REQUIREMENTS

**Requirement**: File Upload Validation
- File exists and not empty
- File type is PDF (or optional JPG/PNG)
- File is readable and not corrupt
- Maximum file size (suggested 25MB)
- Exactly two documents submitted

**Requirement**: Data Validation
- Required fields not empty
- Date formats parseable (flexible format parsing)
- Amount values numeric and positive
- Claim Type in valid set (CASHLESS, REIMBURSEMENT)
- Policy Number format (if applicable)

**Requirement**: Error Handling
- Meaningful error messages for validation failures
- Clear indication of which documents failed validation
- Graceful handling of OCR failures
- Database transaction rollback on critical errors

---

## 11. SECURITY REQUIREMENTS

**Requirement**: Basic Enterprise Security
- No hardcoded credentials (use environment variables)
- Input validation to prevent injection attacks
- File upload validation to prevent malicious uploads
- CORS configuration for frontend/backend communication
- Secure file storage (prevent access via direct URL path)
- HTTPS support (infrastructure-level)

**Requirement**: Audit Trail
- Store all claim modifications with timestamps
- Store all rule evaluation results
- Store decision reason and triggered rules
- Enable future compliance reporting

---

## 12. PERFORMANCE & SCALABILITY CONSIDERATIONS

**Requirement**: Database Indexing
- Index on `claimId` (primary lookup)
- Index on `policyNumber` (search field)
- Index on `status` (filtering)
- Index on `patientName` (normalization-aware)
- Index on `hospitalName` (normalization-aware)
- Index on `admissionDate` (duplicate detection)

**Requirement**: Duplicate Detection
- Query strategy using indexed fields
- Normalized comparison in application layer
- Return potential duplicates, don't auto-reject

**Requirement**: Scalability
- Horizontal scaling support for stateless backend services
- Database connection pooling
- PDF generation may run asynchronously (future enhancement)

---

## 13. TESTING STRATEGY

### 13.1 Unit Testing
- Claim ID generation uniqueness
- Document validation logic
- Text normalization utilities
- All 10 rule implementations
- Decision engine priority logic
- Duplicate detection algorithms
- JSON serialization

### 13.2 Integration Testing
- Complete claim creation flow
- Document upload and OCR
- Data extraction end-to-end
- Rule engine with multiple rules
- Decision engine priority scenarios
- Dashboard search and filter
- PDF generation
- Database transaction handling

### 13.3 Sample Test Scenarios
- Valid claim with all requirements met → APPROVED
- Missing Claim Form → REJECTED
- Missing Combined Document → REJECTED
- Inactive policy on admission date → REJECTED
- Policy number missing → NEEDS_MANUAL_REVIEW
- Patient name mismatch → NEEDS_MANUAL_REVIEW
- Hospital name mismatch → NEEDS_MANUAL_REVIEW
- Date mismatch → NEEDS_MANUAL_REVIEW
- Claimed amount > bill → NEEDS_MANUAL_REVIEW
- Claimed amount > ₹50,000 → NEEDS_MANUAL_REVIEW
- Duplicate claim → NEEDS_MANUAL_REVIEW
- Multiple rule triggers (REJECTED + NEEDS_MANUAL_REVIEW) → REJECTED

---

## 14. CRITICAL BUSINESS CONSTRAINTS

These constraints **CANNOT** be violated:

1. ✅ **Exactly Two Documents Per Claim**
   - One Claim Form
   - One Combined Hospital PDF
   - NOT three separate uploads

2. ✅ **Combined PDF Contains Both Hospital Documents**
   - Discharge Summary extracted from same PDF
   - Final Hospital Bill extracted from same PDF
   - NOT separate uploads

3. ✅ **All 10 Rules Must Be Implemented**
   - Exactly as specified
   - No rule modifications without requirement change

4. ✅ **Final Status Priority Must Be Enforced**
   - REJECTED > NEEDS_MANUAL_REVIEW > APPROVED

5. ✅ **All Extracted Data Must Be Stored**
   - Both PostgreSQL (relational)
   - JSON (complete representation)

6. ✅ **Triggered Rule IDs Must Be Stored**
   - For decision audit and transparency

7. ✅ **PDF Export Must Include Rule Analysis**
   - Shows all rule evaluations and final decision

8. ✅ **OCR Must Support Scanned Documents**
   - Text extraction from PDFs
   - Fallback to Tesseract for scanned documents

---

## 15. TECHNOLOGY STACK (FIXED)

### Frontend
- React + Vite
- JavaScript/TypeScript
- React Router
- Axios
- CSS (modern component styling)

### Backend
- Java
- Spring Boot 3.x
- Maven
- Spring Web MVC
- Spring Data JPA
- Hibernate ORM
- Bean Validation (JSR-380)

### Database
- PostgreSQL 13+
- Connection pooling (HikariCP)
- Flyway or Liquibase (migrations)

### OCR & PDF
- Apache PDFBox (PDF text extraction + generation)
- Tesseract OCR (scanned document processing)

### Testing
- JUnit 5
- Mockito
- Spring Boot Test
- MockMvc

### API Documentation
- Swagger/OpenAPI 3.0

### DevOps
- Docker
- Docker Compose

---

## 16. PHASED DEVELOPMENT APPROACH

The project will be executed in 15 phases:

1. **Phase 1**: Requirement Analysis (CURRENT)
2. **Phase 2**: Low-Level Design & Architecture
3. **Phase 3**: Project Setup (Maven, Vite, Docker)
4. **Phase 4**: Database & JPA Entities
5. **Phase 5**: Document Upload & Validation
6. **Phase 6**: OCR Integration
7. **Phase 7**: Structured Data Extraction
8. **Phase 8**: Rule Engine Implementation
9. **Phase 9**: Decision Engine Implementation
10. **Phase 10**: REST API Implementation
11. **Phase 11**: Frontend Implementation
12. **Phase 12**: PDF Generation & Export
13. **Phase 13**: Comprehensive Testing
14. **Phase 14**: Docker Configuration
15. **Phase 15**: Final Audit & Deployment

Each phase includes:
- Implementation
- Build verification
- Test execution
- Error fixes
- Functionality verification

---

## 17. ASSUMPTIONS & DEPENDENCIES

### Assumptions
1. Admin will provide sample claim documents for testing
2. Tesseract OCR will be installed on the Docker container
3. PostgreSQL is available and accessible
4. Claims will be processed synchronously (user waits for response)
5. PDF generation is acceptable at 5-10 second latency
6. No real PII (names/policy numbers from sample data only)
7. Single-user authentication (future enhancement)
8. No concurrent claim processing conflicts
9. Claim ID sequence is managed at database level

### Dependencies
- PostgreSQL JDBC driver
- Tesseract (system-level)
- Apache PDFBox
- Spring Data JPA
- Validation libraries
- Test frameworks

---

## 18. TECHNICAL RISKS & MITIGATION

| Risk | Impact | Probability | Mitigation |
|------|--------|-------------|-----------|
| Tesseract unavailable | OCR fails | Medium | Containerize with Tesseract, provide clear error messages |
| Corrupt PDF | Processing fails | Medium | Validate before OCR, handle exceptions gracefully |
| OCR accuracy | Extraction errors | High | Manual review rule for uncertainties, audit trail |
| Performance degradation | Slow dashboard | Medium | Database indexing, pagination, caching (future) |
| Duplicate detection false positives | Manual review overload | Medium | Normalized comparison, adjust threshold |
| PDF generation errors | Export fails | Low | Test all edge cases, error handling |
| Timezone inconsistencies | Date mismatch | Low | Store dates in UTC, consistent formatting |

---

## 19. SUCCESS CRITERIA

The project is complete when:

✅ All 10 rules implemented and tested
✅ OCR working for scanned and native PDFs
✅ Dashboard displaying all claims with search/filter
✅ PDF export working with complete rule analysis
✅ All extracted data stored in PostgreSQL + JSON
✅ Decision priority correctly enforced
✅ Unit tests > 80% coverage
✅ Integration tests covering all workflows
✅ Docker image builds and runs successfully
✅ All requirements verified in audit checklist
✅ No hardcoded secrets or credentials
✅ Swagger documentation complete
✅ README with complete setup instructions

---

## 20. REFERENCE VISUAL DESIGN GUIDELINES

The frontend will follow the enterprise insurance application visual language:

**Color Palette**:
- Primary Navy: #071642
- Secondary Navy: #10285C
- Coral/Action: #E85A4F
- Light Lavender: #D9D6E3
- Page Background: #F4F5F7
- White: #FFFFFF
- Border: #D5D7DC
- Primary Text: #172033
- Secondary Text: #6B7280
- Success: Subtle green
- Warning/Manual Review: Subtle amber

**Enterprise Style**:
- Dark navy navigation
- Navy table headers
- White content cards
- Light lavender form sections
- Coral action buttons
- Compact tables
- Structured forms
- Professional status indicators

**Responsive Design**:
- Desktop: Full horizontal navigation, multi-column forms
- Tablet: Compressed spacing, responsive layouts
- Mobile: Stacked cards, single-column forms, horizontal table scroll

---

**NEXT STEP**: Create Low-Level Design document with architecture diagrams, class diagrams, ER diagram, and sequence diagrams.

