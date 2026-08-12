# TPA INSURANCE CLAIM PROCESSING SYSTEM
## LOW-LEVEL DESIGN & ARCHITECTURE

---

## 1. SYSTEM ARCHITECTURE OVERVIEW

```mermaid
graph TB
    UI["React Frontend<br/>Vite + React Router"]
    API["REST API<br/>Spring Boot"]
    AUTH["Authentication<br/>Layer"]
    
    UPLOAD["Document<br/>Upload Service"]
    OCR["OCR Processing<br/>Service"]
    EXTRACT["Data Extraction<br/>Service"]
    RULE["Rule Engine<br/>Service"]
    DECISION["Decision<br/>Service"]
    PDF["PDF Generation<br/>Service"]
    DASHBOARD["Dashboard<br/>Service"]
    
    REPO["Repository<br/>Layer<br/>Spring Data JPA"]
    DB["PostgreSQL<br/>Database"]
    
    CACHE["File Storage<br/>Local/Cloud"]
    TESS["Tesseract<br/>OCR Engine"]
    PDFBOX["Apache PDFBox<br/>PDF Processing"]
    
    UI -->|HTTP/REST| API
    API --> AUTH
    API --> UPLOAD
    API --> DASHBOARD
    API --> PDF
    
    UPLOAD --> OCR
    OCR --> EXTRACT
    EXTRACT --> RULE
    RULE --> DECISION
    DECISION --> REPO
    
    API --> REPO
    REPO --> DB
    
    UPLOAD --> CACHE
    CACHE --> UPLOAD
    
    OCR --> TESS
    OCR --> PDFBOX
    PDF --> PDFBOX
    
    DASHBOARD --> REPO
    
    style UI fill:#E85A4F
    style API fill:#071642,color:#fff
    style DB fill:#071642,color:#fff
    style TESS fill:#10285C,color:#fff
```

---

## 2. BACKEND ARCHITECTURE LAYERS

### 2.1 LAYERED ARCHITECTURE

```
┌─────────────────────────────────────────────────┐
│          REST API Layer (Controllers)           │
│  - ClaimController                              │
│  - DashboardController                          │
│  - ExportController                             │
└──────────────────┬──────────────────────────────┘
                   │
┌──────────────────▼──────────────────────────────┐
│         Service Layer (Business Logic)          │
│  ┌─────────────────────────────────────────┐   │
│  │ ClaimService                             │   │
│  │ - orchestrate claim creation             │   │
│  │ - manage workflow states                 │   │
│  └─────────────────────────────────────────┘   │
│                                                 │
│  ┌─────────────────────────────────────────┐   │
│  │ DocumentService                          │   │
│  │ - validate uploads                       │   │
│  │ - manage file storage                    │   │
│  └─────────────────────────────────────────┘   │
│                                                 │
│  ┌─────────────────────────────────────────┐   │
│  │ OCRService                               │   │
│  │ - PDFTextExtractor                       │   │
│  │ - TesseractOCRProcessor                  │   │
│  └─────────────────────────────────────────┘   │
│                                                 │
│  ┌─────────────────────────────────────────┐   │
│  │ ExtractionService                        │   │
│  │ - ClaimFormExtractor                     │   │
│  │ - DischargeSummaryExtractor              │   │
│  │ - HospitalBillExtractor                  │   │
│  │ - Normalization utilities                │   │
│  └─────────────────────────────────────────┘   │
│                                                 │
│  ┌─────────────────────────────────────────┐   │
│  │ RuleEngineService                        │   │
│  │ - ClaimRuleEngine (orchestrator)         │   │
│  │ - 10 ClaimRule implementations           │   │
│  │ - RuleResult management                  │   │
│  └─────────────────────────────────────────┘   │
│                                                 │
│  ┌─────────────────────────────────────────┐   │
│  │ DecisionService                          │   │
│  │ - Priority logic                         │   │
│  │ - Final status determination             │   │
│  │ - Decision persistence                   │   │
│  └─────────────────────────────────────────┘   │
│                                                 │
│  ┌─────────────────────────────────────────┐   │
│  │ PdfService                               │   │
│  │ - PDF generation                         │   │
│  │ - Content formatting                     │   │
│  └─────────────────────────────────────────┘   │
│                                                 │
│  ┌─────────────────────────────────────────┐   │
│  │ DashboardService                         │   │
│  │ - Search and filtering                   │   │
│  │ - Summary metrics                        │   │
│  │ - Pagination                             │   │
│  └─────────────────────────────────────────┘   │
└──────────────────┬──────────────────────────────┘
                   │
┌──────────────────▼──────────────────────────────┐
│      Repository Layer (Data Access)             │
│  - ClaimRepository                              │
│  - DocumentRepository                           │
│  - PolicyRepository                             │
│  - ClaimFormDataRepository                      │
│  - DischargeSummaryRepository                   │
│  - HospitalBillRepository                       │
│  - ClaimDecisionRepository                      │
│  - RuleResultRepository                         │
└──────────────────┬──────────────────────────────┘
                   │
┌──────────────────▼──────────────────────────────┐
│     Entity Layer (ORM - Hibernate/JPA)          │
│  - Claim (JPA Entity)                           │
│  - Document (JPA Entity)                        │
│  - Policy (JPA Entity)                          │
│  - ClaimFormData (JPA Entity)                   │
│  - DischargeSummary (JPA Entity)                │
│  - HospitalBill (JPA Entity)                    │
│  - ClaimDecision (JPA Entity)                   │
│  - RuleResult (JPA Entity)                      │
└──────────────────┬──────────────────────────────┘
                   │
┌──────────────────▼──────────────────────────────┐
│       Database Layer (PostgreSQL)               │
└──────────────────────────────────────────────────┘
```

---

## 3. PROJECT STRUCTURE

```
tpa-claim-processing-system/
│
├── backend/
│   ├── pom.xml
│   ├── src/main/java/com/tpa/claim/
│   │   ├── controller/
│   │   │   ├── ClaimController.java
│   │   │   ├── DashboardController.java
│   │   │   └── ExportController.java
│   │   │
│   │   ├── service/
│   │   │   ├── ClaimService.java
│   │   │   ├── DocumentService.java
│   │   │   ├── OCRService.java
│   │   │   │   ├── OCRProcessor.java (interface)
│   │   │   │   ├── PDFTextExtractor.java
│   │   │   │   └── TesseractOCRProcessor.java
│   │   │   ├── ExtractionService.java
│   │   │   │   ├── DocumentExtractor.java (interface)
│   │   │   │   ├── ClaimFormExtractor.java
│   │   │   │   ├── DischargeSummaryExtractor.java
│   │   │   │   └── HospitalBillExtractor.java
│   │   │   ├── RuleEngineService.java
│   │   │   ├── DecisionService.java
│   │   │   ├── PdfService.java
│   │   │   └── DashboardService.java
│   │   │
│   │   ├── repository/
│   │   │   ├── ClaimRepository.java
│   │   │   ├── DocumentRepository.java
│   │   │   ├── PolicyRepository.java
│   │   │   ├── ClaimFormDataRepository.java
│   │   │   ├── DischargeSummaryRepository.java
│   │   │   ├── HospitalBillRepository.java
│   │   │   ├── ClaimDecisionRepository.java
│   │   │   └── RuleResultRepository.java
│   │   │
│   │   ├── entity/
│   │   │   ├── Claim.java
│   │   │   ├── Document.java
│   │   │   ├── Policy.java
│   │   │   ├── ClaimFormData.java
│   │   │   ├── DischargeSummary.java
│   │   │   ├── HospitalBill.java
│   │   │   ├── ClaimDecision.java
│   │   │   └── RuleResult.java
│   │   │
│   │   ├── dto/
│   │   │   ├── ClaimRequest.java
│   │   │   ├── ClaimResponse.java
│   │   │   ├── ClaimDetailResponse.java
│   │   │   ├── DashboardResponse.java
│   │   │   ├── RuleResultDTO.java
│   │   │   ├── DecisionDTO.java
│   │   │   └── ErrorResponse.java
│   │   │
│   │   ├── rule/
│   │   │   ├── ClaimRule.java (interface)
│   │   │   ├── ClaimContext.java
│   │   │   ├── RuleResult.java
│   │   │   ├── ClaimRuleEngine.java
│   │   │   ├── rules/
│   │   │   │   ├── Rule01ClaimFormMissing.java
│   │   │   │   ├── Rule02CombinedDocumentMissing.java
│   │   │   │   ├── Rule03PolicyInactive.java
│   │   │   │   ├── Rule04PolicyNumberMissing.java
│   │   │   │   ├── Rule05PatientNameMismatch.java
│   │   │   │   ├── Rule06HospitalNameMismatch.java
│   │   │   │   ├── Rule07DateMismatch.java
│   │   │   │   ├── Rule08ClaimedAmountExceedsBill.java
│   │   │   │   ├── Rule09HighClaimAmount.java
│   │   │   │   └── Rule10DuplicateClaim.java
│   │   │   └── RuleFactory.java
│   │   │
│   │   ├── util/
│   │   │   ├── StringNormalizer.java
│   │   │   ├── DateParser.java
│   │   │   ├── AmountParser.java
│   │   │   ├── ClaimIdGenerator.java
│   │   │   └── JsonBuilder.java
│   │   │
│   │   ├── enums/
│   │   │   ├── ClaimStatus.java (APPROVED, REJECTED, NEEDS_MANUAL_REVIEW)
│   │   │   ├── DocumentType.java (CLAIM_FORM, COMBINED_HOSPITAL_DOCUMENT)
│   │   │   ├── ClaimType.java (CASHLESS, REIMBURSEMENT)
│   │   │   ├── RuleOutcome.java (APPROVED, REJECTED, NEEDS_MANUAL_REVIEW)
│   │   │   ├── ProcessingStatus.java (PENDING, PROCESSING, COMPLETED, FAILED)
│   │   │   └── PolicyStatus.java (ACTIVE, INACTIVE)
│   │   │
│   │   ├── exception/
│   │   │   ├── ClaimProcessingException.java
│   │   │   ├── DocumentValidationException.java
│   │   │   ├── OCRException.java
│   │   │   ├── ExtractionException.java
│   │   │   ├── RuleEngineException.java
│   │   │   └── GlobalExceptionHandler.java
│   │   │
│   │   ├── config/
│   │   │   ├── SwaggerConfig.java
│   │   │   ├── DatabaseConfig.java
│   │   │   └── AppConfig.java
│   │   │
│   │   └── Application.java
│   │
│   ├── src/main/resources/
│   │   ├── application.yml
│   │   ├── application-dev.yml
│   │   ├── application-prod.yml
│   │   └── db/migration/
│   │       └── V1__initial_schema.sql
│   │
│   └── src/test/java/com/tpa/claim/
│       ├── rule/
│       │   ├── Rule01Test.java
│       │   ├── Rule02Test.java
│       │   └── ... (tests for all 10 rules)
│       │
│       ├── service/
│       │   ├── ClaimServiceTest.java
│       │   ├── OCRServiceTest.java
│       │   ├── ExtractionServiceTest.java
│       │   ├── RuleEngineServiceTest.java
│       │   ├── DecisionServiceTest.java
│       │   └── PdfServiceTest.java
│       │
│       ├── controller/
│       │   ├── ClaimControllerTest.java
│       │   ├── DashboardControllerTest.java
│       │   └── ExportControllerTest.java
│       │
│       └── util/
│           ├── StringNormalizerTest.java
│           ├── DateParserTest.java
│           └── AmountParserTest.java
│
├── frontend/
│   ├── package.json
│   ├── vite.config.js
│   ├── src/
│   │   ├── main.jsx
│   │   ├── index.css
│   │   │
│   │   ├── components/
│   │   │   ├── Header.jsx
│   │   │   ├── Sidebar.jsx
│   │   │   ├── PageHeader.jsx
│   │   │   ├── SummaryCard.jsx
│   │   │   ├── DataTable.jsx
│   │   │   ├── StatusBadge.jsx
│   │   │   ├── UploadCard.jsx
│   │   │   ├── FormSection.jsx
│   │   │   ├── Modal.jsx
│   │   │   ├── LoadingIndicator.jsx
│   │   │   ├── ErrorMessage.jsx
│   │   │   ├── Pagination.jsx
│   │   │   ├── FilterBar.jsx
│   │   │   └── RuleResultTable.jsx
│   │   │
│   │   ├── pages/
│   │   │   ├── Dashboard.jsx
│   │   │   ├── CreateClaim.jsx
│   │   │   ├── ClaimDetails.jsx
│   │   │   └── NotFound.jsx
│   │   │
│   │   ├── services/
│   │   │   ├── claimService.js
│   │   │   ├── dashboardService.js
│   │   │   ├── pdfService.js
│   │   │   └── apiClient.js
│   │   │
│   │   ├── hooks/
│   │   │   ├── useFetch.js
│   │   │   └── useForm.js
│   │   │
│   │   ├── utils/
│   │   │   ├── dateFormatter.js
│   │   │   ├── amountFormatter.js
│   │   │   └── constants.js
│   │   │
│   │   ├── types/
│   │   │   ├── claim.d.ts
│   │   │   └── api.d.ts
│   │   │
│   │   ├── assets/
│   │   │   ├── colors.js
│   │   │   └── logo.svg
│   │   │
│   │   └── App.jsx
│   │
│   └── public/
│
├── database/
│   ├── schema.sql
│   ├── data.sql
│   └── indexes.sql
│
├── docker/
│   ├── Dockerfile.backend
│   ├── Dockerfile.frontend
│   └── docker-compose.yml
│
├── docs/
│   ├── 01-PROJECT-UNDERSTANDING.md
│   ├── 02-LOW-LEVEL-DESIGN.md
│   ├── 03-DATABASE-DESIGN.md
│   ├── 04-API-DOCUMENTATION.md
│   ├── 05-RULE-ENGINE-DESIGN.md
│   └── 06-DEVELOPMENT-GUIDE.md
│
├── sample-documents/
│   ├── sample-claim-form.pdf
│   ├── sample-combined-hospital-doc.pdf
│   └── README.md
│
└── README.md
```

---

## 4. DATABASE ENTITY RELATIONSHIP DIAGRAM

```mermaid
erDiagram
    CLAIM ||--o| CLAIM_DECISION : "has"
    CLAIM ||--|{ DOCUMENT : "contains"
    CLAIM ||--o| CLAIM_FORM_DATA : "has"
    CLAIM ||--o| DISCHARGE_SUMMARY : "has"
    CLAIM ||--o| HOSPITAL_BILL : "has"
    CLAIM ||--o| POLICY : "references"
    CLAIM ||--|{ RULE_RESULT : "evaluated-by"
    
    CLAIM {
        bigint id PK
        string claim_id UK "CLM-YYYY-XXXXXX"
        timestamp created_date
        timestamp processed_date
        string status "APPROVED/REJECTED/NEEDS_MANUAL_REVIEW"
        text decision_reason
        jsonb claim_json "Complete claim representation"
        bigint policy_id FK
    }
    
    DOCUMENT {
        bigint id PK
        bigint claim_id FK
        string document_type "CLAIM_FORM/COMBINED_HOSPITAL_DOCUMENT"
        string file_name
        string file_type "PDF/JPG/PNG"
        bigint file_size
        string storage_path
        timestamp upload_date
        string processing_status "PENDING/PROCESSING/COMPLETED/FAILED"
        text raw_ocr_text "For audit trail"
    }
    
    POLICY {
        bigint id PK
        string policy_number
        string policy_id
        string policy_name
        string carrier_name
        string customer_name
        date policy_start_date
        date policy_end_date
        string status "ACTIVE/INACTIVE"
        timestamp created_date
    }
    
    CLAIM_FORM_DATA {
        bigint id PK
        bigint claim_id FK
        string policy_number
        string policy_id
        string customer_name
        string carrier_name
        string policy_name
        string patient_name
        string patient_name_normalized
        string hospital_name
        string hospital_name_normalized
        date admission_date
        date discharge_date
        decimal claimed_amount
        string claim_type "CASHLESS/REIMBURSEMENT"
        jsonb raw_extracted_data
    }
    
    DISCHARGE_SUMMARY {
        bigint id PK
        bigint claim_id FK
        string patient_name
        string patient_name_normalized
        string hospital_name
        string hospital_name_normalized
        date admission_date
        date discharge_date
        text diagnosis
        jsonb raw_extracted_data
    }
    
    HOSPITAL_BILL {
        bigint id PK
        bigint claim_id FK
        string patient_name
        string patient_name_normalized
        string hospital_name
        string hospital_name_normalized
        string bill_number
        date bill_date
        decimal total_bill_amount
        jsonb raw_extracted_data
    }
    
    CLAIM_DECISION {
        bigint id PK
        bigint claim_id FK
        string final_status "APPROVED/REJECTED/NEEDS_MANUAL_REVIEW"
        text triggered_rule_ids "Comma-separated"
        text decision_reason
        timestamp decision_date
    }
    
    RULE_RESULT {
        bigint id PK
        bigint claim_id FK
        string rule_id "RULE-01 to RULE-10"
        string rule_name
        boolean passed
        boolean triggered
        string outcome "APPROVED/REJECTED/NEEDS_MANUAL_REVIEW"
        text reason
        timestamp evaluated_date
    }
```

---

## 5. SEQUENCE DIAGRAMS

### 5.1 CLAIM CREATION & PROCESSING FLOW

```mermaid
sequenceDiagram
    participant UI as React UI
    participant API as Spring API
    participant CLAIM as ClaimService
    participant DOC as DocumentService
    participant OCR as OCRService
    participant EXTRACT as ExtractionService
    participant RULE as RuleEngineService
    participant DECISION as DecisionService
    participant REPO as Repository
    participant DB as PostgreSQL
    
    UI->>API: POST /api/claims (multipart: claimForm, combinedDoc)
    API->>CLAIM: createClaim(documents)
    
    CLAIM->>DOC: validateDocuments(documents)
    DOC-->>CLAIM: validation passed
    
    CLAIM->>CLAIM: generateClaimId()
    activate REPO
    REPO->>DB: INSERT Claim (status=PROCESSING)
    DB-->>REPO: claimId
    REPO-->>CLAIM: claimId
    deactivate REPO
    
    CLAIM->>DOC: storeDocuments(claimId, documents)
    DOC->>DOC: save to file storage
    activate REPO
    REPO->>DB: INSERT Documents
    DB-->>REPO: documentIds
    REPO-->>DOC: documentIds
    deactivate REPO
    DOC-->>CLAIM: documents stored
    
    CLAIM->>OCR: processDocuments(claimId, documents)
    OCR->>OCR: PDFTextExtractor.extract() OR TesseractOCR()
    OCR-->>CLAIM: raw OCR text
    
    activate REPO
    REPO->>DB: UPDATE Document (raw_ocr_text)
    DB-->>REPO: updated
    REPO-->>CLAIM: confirmed
    deactivate REPO
    
    CLAIM->>EXTRACT: extractStructuredData(claimId, ocrText)
    EXTRACT->>EXTRACT: ClaimFormExtractor.extract()
    EXTRACT->>EXTRACT: DischargeSummaryExtractor.extract()
    EXTRACT->>EXTRACT: HospitalBillExtractor.extract()
    
    activate REPO
    REPO->>DB: INSERT ClaimFormData, DischargeSummary, HospitalBill
    DB-->>REPO: dataIds
    REPO-->>EXTRACT: dataIds
    deactivate REPO
    
    EXTRACT-->>CLAIM: structured data stored
    
    CLAIM->>RULE: evaluateRules(claimId)
    RULE->>RULE: ClaimRuleEngine.evaluate(context)
    loop For each of 10 rules
        RULE->>RULE: rule.evaluate(context)
        RULE->>RULE: store RuleResult
    end
    
    activate REPO
    REPO->>DB: INSERT RuleResults (all 10 rules)
    DB-->>REPO: ruleResultIds
    REPO-->>RULE: ruleResultIds
    deactivate REPO
    
    RULE-->>CLAIM: all rules evaluated
    
    CLAIM->>DECISION: determineDecision(claimId)
    DECISION->>DECISION: apply priority logic (REJECTED > MANUAL > APPROVED)
    
    activate REPO
    REPO->>DB: INSERT ClaimDecision
    DB-->>REPO: decisionId
    REPO-->>DECISION: decisionId
    deactivate REPO
    
    DECISION->>DECISION: buildClaimJSON()
    
    activate REPO
    REPO->>DB: UPDATE Claim (status=COMPLETED, claim_json, decision_reason)
    DB-->>REPO: updated
    REPO-->>DECISION: confirmed
    deactivate REPO
    
    DECISION-->>CLAIM: decision determined
    
    CLAIM-->>API: claim processed
    API-->>UI: ClaimResponse (claimId, status, details)
    UI->>UI: Redirect to Claim Details page
```

### 5.2 DASHBOARD SEARCH FLOW

```mermaid
sequenceDiagram
    participant UI as React Dashboard
    participant API as Spring API
    participant DASHBOARD as DashboardService
    participant REPO as Repository
    participant DB as PostgreSQL
    
    UI->>API: GET /api/claims?claimId=CLM&status=APPROVED&page=1&size=10
    API->>DASHBOARD: searchClaims(filters, pagination)
    
    DASHBOARD->>REPO: findByFilters(claimId, status, page, size)
    REPO->>DB: SELECT * FROM claim WHERE (status = ? OR ?) LIMIT ? OFFSET ?
    DB-->>REPO: claims data
    
    REPO->>DB: SELECT COUNT(*) FROM claim WHERE (status = ? OR ?)
    DB-->>REPO: total count
    
    REPO-->>DASHBOARD: claims + total
    
    DASHBOARD->>DASHBOARD: buildResponse(claims, page, size, total)
    DASHBOARD-->>API: DashboardResponse
    API-->>UI: DashboardResponse
    
    UI->>UI: Render table + summary cards
```

### 5.3 PDF EXPORT FLOW

```mermaid
sequenceDiagram
    participant UI as React UI
    participant API as Spring API
    participant PDF as PdfService
    participant REPO as Repository
    participant DB as PostgreSQL
    participant PDFBOX as PDFBox
    
    UI->>API: GET /api/claims/{claimId}/pdf
    API->>PDF: generatePdf(claimId)
    
    PDF->>REPO: findClaimWithAllData(claimId)
    REPO->>DB: SELECT claim, policy, formData, discharge, bill, decision, rules
    DB-->>REPO: complete claim data
    REPO-->>PDF: claimData
    
    PDF->>PDF: format claim info
    PDF->>PDF: format rule results
    PDF->>PDF: format final decision
    PDF->>PDFBOX: PDFBox.createDocument()
    PDFBOX->>PDFBOX: add header
    PDFBOX->>PDFBOX: add sections
    PDFBOX->>PDFBOX: add footer
    PDFBOX-->>PDF: PDF bytes
    
    PDF-->>API: PDF stream
    API-->>UI: PDF file (content-disposition: attachment)
    UI->>UI: Download PDF
```

---

## 6. CLASS DIAGRAM - RULE ENGINE

```mermaid
classDiagram
    class ClaimRule {
        <<interface>>
        +String getRuleId()
        +String getRuleName()
        +RuleResult evaluate(ClaimContext context)
    }
    
    class ClaimContext {
        -Claim claim
        -ClaimFormData formData
        -DischargeSummary dischargeSummary
        -HospitalBill hospitalBill
        -List~Policy~ policies
        -List~Claim~ existingClaims
        +getClaim() Claim
        +getFormData() ClaimFormData
        +getDischargeSummary() DischargeSummary
        +getHospitalBill() HospitalBill
        +getPolicies() List
        +getExistingClaims() List
    }
    
    class RuleResult {
        -String ruleId
        -String ruleName
        -boolean passed
        -boolean triggered
        -RuleOutcome outcome
        -String reason
        -LocalDateTime evaluatedDate
        +getRuleId() String
        +isPassed() boolean
        +isTriggered() boolean
        +getOutcome() RuleOutcome
        +getReason() String
    }
    
    class ClaimRuleEngine {
        -List~ClaimRule~ rules
        +evaluateAllRules(ClaimContext context)$ Map
        +getHighestOutcome(List~RuleResult~)$ RuleOutcome
        +getTriggeredRuleIds(List~RuleResult~)$ List
    }
    
    class Rule01ClaimFormMissing {
        +getRuleId() String
        +getRuleName() String
        +evaluate(ClaimContext context) RuleResult
    }
    
    class Rule02CombinedDocumentMissing {
        +getRuleId() String
        +getRuleName() String
        +evaluate(ClaimContext context) RuleResult
    }
    
    class Rule03PolicyInactive {
        +getRuleId() String
        +getRuleName() String
        +evaluate(ClaimContext context) RuleResult
        -isActivoOnDate(Policy, LocalDate) boolean
    }
    
    class Rule04PolicyNumberMissing {
        +getRuleId() String
        +getRuleName() String
        +evaluate(ClaimContext context) RuleResult
    }
    
    class Rule05PatientNameMismatch {
        +getRuleId() String
        +getRuleName() String
        +evaluate(ClaimContext context) RuleResult
        -normalizeAndCompare(String, String)$ boolean
    }
    
    class Rule06HospitalNameMismatch {
        +getRuleId() String
        +getRuleName() String
        +evaluate(ClaimContext context) RuleResult
        -normalizeAndCompare(String, String)$ boolean
    }
    
    class Rule07DateMismatch {
        +getRuleId() String
        +getRuleName() String
        +evaluate(ClaimContext context) RuleResult
    }
    
    class Rule08ClaimedAmountExceedsBill {
        +getRuleId() String
        +getRuleName() String
        +evaluate(ClaimContext context) RuleResult
    }
    
    class Rule09HighClaimAmount {
        +getRuleId() String
        +getRuleName() String
        +evaluate(ClaimContext context) RuleResult
        -threshold: BigDecimal
    }
    
    class Rule10DuplicateClaim {
        +getRuleId() String
        +getRuleName() String
        +evaluate(ClaimContext context) RuleResult
        -findDuplicate(ClaimContext)$ Claim
    }
    
    class RuleOutcome {
        <<enum>>
        APPROVED
        REJECTED
        NEEDS_MANUAL_REVIEW
    }
    
    ClaimRule <|.. Rule01ClaimFormMissing
    ClaimRule <|.. Rule02CombinedDocumentMissing
    ClaimRule <|.. Rule03PolicyInactive
    ClaimRule <|.. Rule04PolicyNumberMissing
    ClaimRule <|.. Rule05PatientNameMismatch
    ClaimRule <|.. Rule06HospitalNameMismatch
    ClaimRule <|.. Rule07DateMismatch
    ClaimRule <|.. Rule08ClaimedAmountExceedsBill
    ClaimRule <|.. Rule09HighClaimAmount
    ClaimRule <|.. Rule10DuplicateClaim
    
    ClaimRuleEngine --> ClaimRule
    ClaimRuleEngine --> ClaimContext
    ClaimRuleEngine --> RuleResult
    RuleResult --> RuleOutcome
```

---

## 7. OCR PROCESSING ARCHITECTURE

```mermaid
graph TD
    PDF["Uploaded PDF"]
    
    PDF --> CHECK{"Has Extractable Text?"}
    
    CHECK -->|YES| PDFBOX["Apache PDFBox<br/>PDFTextExtractor"]
    CHECK -->|NO| RENDER["Render PDF to Images<br/>PDFBox Page2Image"]
    
    PDFBOX --> TEXT["Extract Text<br/>from PDF"]
    RENDER --> TESS["Tesseract OCR<br/>Process Images"]
    
    TEXT --> VALIDATE{"Text Empty?"}
    TESS --> VALIDATE
    
    VALIDATE -->|YES| FAIL["OCR Failure<br/>Log Error"]
    VALIDATE -->|NO| NORM["Raw OCR Text<br/>Store for Audit"]
    
    NORM --> EXTRACT["Pass to<br/>ExtractionService"]
    
    FAIL --> ERROR["Return Error<br/>to UI"]
    
    style PDF fill:#E85A4F
    style EXTRACT fill:#071642,color:#fff
    style ERROR fill:#D9D6E3
```

---

## 8. DECISION ENGINE LOGIC

```mermaid
flowchart TD
    A["10 Rules Evaluated<br/>All RuleResults Collected"] --> B{"Any REJECTED<br/>outcome?"}
    
    B -->|YES| C["Final Status = REJECTED"]
    B -->|NO| D{"Any NEEDS_MANUAL_REVIEW<br/>outcome?"}
    
    D -->|YES| E["Final Status = NEEDS_MANUAL_REVIEW"]
    D -->|NO| F["Final Status = APPROVED"]
    
    C --> G["Collect Triggered Rule IDs"]
    E --> G
    F --> G
    
    G --> H["Generate Decision Reason"]
    H --> I["Store in ClaimDecision"]
    I --> J["Update Claim Status"]
    J --> K["Build Claim JSON"]
    K --> L["Return Response to UI"]
    
    style A fill:#E85A4F
    style C fill:#D9D6E3
    style E fill:#D9D6E3
    style F fill:#D9D6E3
    style L fill:#071642,color:#fff
```

---

## 9. DATA EXTRACTION STRATEGY

```mermaid
graph TD
    OCR["Raw OCR Text<br/>from Document"]
    
    OCR --> IDENTIFY{"Identify<br/>Document Type"}
    
    IDENTIFY -->|Claim Form| CF["ClaimFormExtractor"]
    IDENTIFY -->|Discharge Summary| DS["DischargeSummaryExtractor"]
    IDENTIFY -->|Hospital Bill| HB["HospitalBillExtractor"]
    
    CF --> CF1["Extract Policy Number"]
    CF --> CF2["Extract Customer Name"]
    CF --> CF3["Extract Patient Name"]
    CF --> CF4["Extract Hospital Name"]
    CF --> CF5["Extract Admission/Discharge Dates"]
    CF --> CF6["Extract Claimed Amount"]
    CF --> CF7["Extract Claim Type"]
    
    DS --> DS1["Extract Patient Name"]
    DS --> DS2["Extract Hospital Name"]
    DS --> DS3["Extract Admission/Discharge Dates"]
    DS --> DS4["Extract Diagnosis"]
    
    HB --> HB1["Extract Patient Name"]
    HB --> HB2["Extract Hospital Name"]
    HB --> HB3["Extract Bill Number"]
    HB --> HB4["Extract Bill Date"]
    HB --> HB5["Extract Total Bill Amount"]
    
    CF1 --> NORM["Apply Normalization"]
    CF2 --> NORM
    CF3 --> NORM
    CF4 --> NORM
    CF5 --> NORM
    CF6 --> NORM
    CF7 --> NORM
    
    DS1 --> NORM
    DS2 --> NORM
    DS3 --> NORM
    DS4 --> NORM
    
    HB1 --> NORM
    HB2 --> NORM
    HB3 --> NORM
    HB4 --> NORM
    HB5 --> NORM
    
    NORM --> STORE["Store Normalized + Raw<br/>Values in Database"]
    
    style OCR fill:#E85A4F
    style NORM fill:#10285C,color:#fff
    style STORE fill:#071642,color:#fff
```

---

## 10. FRONTEND COMPONENT HIERARCHY

```mermaid
graph TD
    APP["App.jsx<br/>Router Setup"]
    
    APP --> LAYOUT["Layout<br/>Header + Sidebar"]
    
    LAYOUT --> DASHBOARD["Dashboard Page"]
    LAYOUT --> CREATE["Create Claim Page"]
    LAYOUT --> DETAILS["Claim Details Page"]
    
    DASHBOARD --> DC["Dashboard Summary<br/>Cards"]
    DASHBOARD --> DT["Claims Data Table"]
    DASHBOARD --> DF["Filter/Search Bar"]
    DASHBOARD --> DP["Pagination"]
    
    CREATE --> CU1["Upload Section 1<br/>Claim Form"]
    CREATE --> CU2["Upload Section 2<br/>Combined Hospital PDF"]
    CREATE --> CPI["Processing Indicator"]
    CREATE --> CRE["Results/Errors"]
    
    DETAILS --> DI["Claim Information<br/>Card"]
    DETAILS --> DP1["Discharge Summary<br/>Card"]
    DETAILS --> DB["Hospital Bill<br/>Card"]
    DETAILS --> DR["Rule Results<br/>Table"]
    DETAILS --> DD["Final Decision<br/>Panel"]
    DETAILS --> DE["Export PDF<br/>Button"]
    
    style APP fill:#071642,color:#fff
    style LAYOUT fill:#10285C,color:#fff
    style DASHBOARD fill:#E85A4F
    style CREATE fill:#E85A4F
    style DETAILS fill:#E85A4F
```

---

## 11. API ENDPOINTS SPECIFICATION

### CLAIM MANAGEMENT
```
POST   /api/claims                      Create Claim (multipart form-data)
GET    /api/claims                      List Claims (with search/filter/pagination)
GET    /api/claims/{claimId}            Get Claim Details
GET    /api/claims/{claimId}/extracted-data   Get Extracted Structured Data
GET    /api/claims/{claimId}/rules      Get All Rule Results
GET    /api/claims/{claimId}/pdf        Export Claim as PDF
```

### DASHBOARD
```
GET    /api/dashboard                   Get Dashboard Summary (total, approved, rejected, manual)
GET    /api/dashboard/claims            Get Dashboard Claims Table Data
```

---

## 12. EXCEPTION HIERARCHY

```
Exception
├── ClaimProcessingException
│   ├── DocumentValidationException
│   ├── OCRException
│   ├── ExtractionException
│   ├── RuleEngineException
│   └── PdfGenerationException
├── DatabaseException
└── ConfigurationException
```

---

## 13. VALIDATION FLOW

```mermaid
graph TD
    UPL["Document Upload"]
    
    UPL --> V1{"Files Exist?"}
    V1 -->|NO| E1["Error: No files selected"]
    V1 -->|YES| V2{"Exactly 2 Files?"}
    
    V2 -->|NO| E2["Error: Exactly 2 docs required"]
    V2 -->|YES| V3{"PDF Format?"}
    
    V3 -->|NO| E3["Error: Invalid file type"]
    V3 -->|YES| V4{"File Size Valid<br/>< 25MB?"}
    
    V4 -->|NO| E4["Error: File too large"]
    V4 -->|YES| V5{"PDF Readable?"}
    
    V5 -->|NO| E5["Error: Corrupt PDF"]
    V5 -->|YES| PASS["Validation Passed<br/>Proceed to OCR"]
    
    E1 --> REJECT["Return to Upload Form"]
    E2 --> REJECT
    E3 --> REJECT
    E4 --> REJECT
    E5 --> REJECT
    
    style UPL fill:#E85A4F
    style PASS fill:#071642,color:#fff
    style REJECT fill:#D9D6E3
```

---

**NEXT STEP**: Create DATABASE DESIGN document with detailed schema, indexes, and sample data structure.

