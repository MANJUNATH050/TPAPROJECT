# TPA INSURANCE CLAIM PROCESSING SYSTEM
## DEVELOPMENT PLAN & IMPLEMENTATION ROADMAP

---

## 1. DEVELOPMENT APPROACH

This project will be developed in 15 structured phases. Each phase includes:
- **Planning**: Define scope and deliverables
- **Implementation**: Write code and create artifacts
- **Build Verification**: Ensure code compiles
- **Testing**: Run unit and integration tests
- **Validation**: Verify functionality works as designed
- **Checkpoint**: Document completion and move to next phase

**Total Estimated Duration**: 8-12 weeks for full system

---

## 2. PHASE BREAKDOWN

---

## PHASE 1: ENVIRONMENT SETUP & PROJECT STRUCTURE

**Duration**: 1-2 days
**Status**: Foundation layer

### 1.1 Deliverables

**Backend Project**:
- [ ] Maven project structure initialized
- [ ] Spring Boot 3.x configured with all required dependencies
- [ ] Database connection configured for PostgreSQL
- [ ] Application properties files (dev, prod, test)
- [ ] Lombok and other utilities configured
- [ ] Project compiles without errors

**Frontend Project**:
- [ ] React + Vite project initialized
- [ ] React Router configured
- [ ] Axios HTTP client configured
- [ ] CSS framework/tailwind configured
- [ ] Component folder structure created
- [ ] Development server runs successfully

**Database**:
- [ ] PostgreSQL installed and running
- [ ] Database created (`tpa_claim`)
- [ ] Schema initialized (all tables created)
- [ ] Indexes created
- [ ] Sample policy data inserted

**Docker**:
- [ ] Dockerfile for backend created
- [ ] Dockerfile for frontend created
- [ ] docker-compose.yml configured
- [ ] All services start with `docker compose up --build`

**Documentation**:
- [ ] README.md created with setup instructions
- [ ] Environment variables documented
- [ ] Database connection documented
- [ ] Project structure documented

### 1.2 Tools & Dependencies

**Backend (pom.xml)**:
```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-web</artifactId>
    <version>3.2.0</version>
</dependency>
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-data-jpa</artifactId>
    <version>3.2.0</version>
</dependency>
<dependency>
    <groupId>org.postgresql</groupId>
    <artifactId>postgresql</artifactId>
    <version>42.7.0</version>
</dependency>
<dependency>
    <groupId>org.springdoc</groupId>
    <artifactId>springdoc-openapi-starter-webmvc-ui</artifactId>
    <version>2.0.0</version>
</dependency>
<dependency>
    <groupId>org.projectlombok</groupId>
    <artifactId>lombok</artifactId>
    <version>1.18.30</version>
    <scope>provided</scope>
</dependency>
<dependency>
    <groupId>org.junit.jupiter</groupId>
    <artifactId>junit-jupiter</artifactId>
    <version>5.9.0</version>
    <scope>test</scope>
</dependency>
<dependency>
    <groupId>org.mockito</groupId>
    <artifactId>mockito-core</artifactId>
    <version>5.2.0</version>
    <scope>test</scope>
</dependency>
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-test</artifactId>
    <version>3.2.0</version>
    <scope>test</scope>
</dependency>
<dependency>
    <groupId>org.apache.pdfbox</groupId>
    <artifactId>pdfbox</artifactId>
    <version>3.0.0</version>
</dependency>
```

**Frontend (package.json)**:
```json
{
  "dependencies": {
    "react": "^18.2.0",
    "react-dom": "^18.2.0",
    "react-router-dom": "^6.14.0",
    "axios": "^1.4.0"
  },
  "devDependencies": {
    "vite": "^4.4.0",
    "@vitejs/plugin-react": "^4.0.0"
  }
}
```

### 1.3 Checkpoint

- [ ] Backend compiles: `mvn clean compile`
- [ ] Frontend starts: `npm run dev`
- [ ] Database connected: Test connection in application.yml
- [ ] Docker builds: `docker compose build`
- [ ] All required files created and in place

---

## PHASE 2: DATABASE IMPLEMENTATION

**Duration**: 2-3 days
**Depends On**: Phase 1
**Status**: Data layer

### 2.1 Deliverables

**Database Schema**:
- [ ] POLICY table created with all columns and constraints
- [ ] CLAIM table created with unique claim_id index
- [ ] DOCUMENT table created with document type constraints
- [ ] CLAIM_FORM_DATA table created
- [ ] DISCHARGE_SUMMARY table created
- [ ] HOSPITAL_BILL table created
- [ ] CLAIM_DECISION table created
- [ ] RULE_RESULT table created with unique constraint
- [ ] All foreign keys created correctly
- [ ] All indexes created for performance
- [ ] All check constraints enforced

**Sample Data**:
- [ ] 3-5 sample policies inserted
- [ ] Database migrations prepared (Flyway/Liquibase)
- [ ] Schema validation script created

**JPA Entities**:
- [ ] Policy.java entity created
- [ ] Claim.java entity created
- [ ] Document.java entity created
- [ ] ClaimFormData.java entity created
- [ ] DischargeSummary.java entity created
- [ ] HospitalBill.java entity created
- [ ] ClaimDecision.java entity created
- [ ] RuleResult.java entity created
- [ ] All relationships properly configured with @ManyToOne, @OneToOne
- [ ] All annotations (@Entity, @Table, @Column) properly applied
- [ ] Lombok @Data/@Getter/@Setter used to reduce boilerplate

**Repositories**:
- [ ] ClaimRepository interface created (extends JpaRepository)
- [ ] DocumentRepository interface created
- [ ] PolicyRepository interface created
- [ ] ClaimFormDataRepository interface created
- [ ] DischargeSummaryRepository interface created
- [ ] HospitalBillRepository interface created
- [ ] ClaimDecisionRepository interface created
- [ ] RuleResultRepository interface created
- [ ] Custom query methods created for search/filter

### 2.2 Database Query Examples

**Find claims by status**:
```java
List<Claim> findByStatus(ClaimStatus status);
```

**Find claim by claim ID**:
```java
Claim findByClaimId(String claimId);
```

**Find documents by claim**:
```java
List<Document> findByClaimId(Long claimId);
```

**Custom query for duplicate detection**:
```java
@Query("SELECT c FROM Claim c WHERE c.claimId != :claimId " +
       "AND c.status != 'REJECTED' " +
       "AND EXISTS (SELECT 1 FROM ClaimFormData cfd WHERE cfd.claim.id = c.id " +
       "AND cfd.policyNumber = :policyNumber)")
List<Claim> findPotentialDuplicates(@Param("claimId") String claimId, 
                                    @Param("policyNumber") String policyNumber);
```

### 2.3 Checkpoint

- [ ] All tables exist in PostgreSQL
- [ ] All entities compile
- [ ] All repositories compile
- [ ] Sample data queries work: `select * from policy;`
- [ ] Spring Data JPA finds entities correctly

---

## PHASE 3: ENUM & DTO DEFINITIONS

**Duration**: 1 day
**Depends On**: Phase 2
**Status**: Model layer

### 3.1 Enumerations

**Enums to Create**:
- [ ] ClaimStatus (APPROVED, REJECTED, NEEDS_MANUAL_REVIEW, PROCESSING, PENDING)
- [ ] DocumentType (CLAIM_FORM, COMBINED_HOSPITAL_DOCUMENT)
- [ ] ClaimType (CASHLESS, REIMBURSEMENT)
- [ ] RuleOutcome (APPROVED, REJECTED, NEEDS_MANUAL_REVIEW)
- [ ] ProcessingStatus (PENDING, PROCESSING, COMPLETED, FAILED)
- [ ] PolicyStatus (ACTIVE, INACTIVE)

### 3.2 Data Transfer Objects (DTOs)

**Request DTOs**:
- [ ] ClaimRequest (for create claim endpoint)

**Response DTOs**:
- [ ] ClaimResponse (for claim creation response)
- [ ] ClaimDetailResponse (for claim details endpoint)
- [ ] ClaimListResponse (for claim list with pagination)
- [ ] DashboardResponse (for dashboard summary)
- [ ] RuleResultDTO (for rule result display)
- [ ] DecisionDTO (for decision display)
- [ ] ErrorResponse (for error responses)
- [ ] PaginationDTO (for pagination metadata)

### 3.3 Example DTO

```java
@Data
@AllArgsConstructor
@NoArgsConstructor
public class ClaimResponse {
    private String claimId;
    private ClaimStatus status;
    private String message;
    private LocalDateTime processedDate;
    private Map<String, Object> details;
}
```

### 3.4 Checkpoint

- [ ] All enums compile
- [ ] All DTOs compile
- [ ] JSON serialization works
- [ ] DTO tests pass

---

## PHASE 4: UTILITY & NORMALIZATION SERVICES

**Duration**: 2-3 days
**Depends On**: Phase 3
**Status**: Support layer

### 4.1 Deliverables

**Text Normalization**:
- [ ] StringNormalizer.java created
  - `normalize(String input)`: Converts to lowercase, trims, removes extra spaces
  - `normalizeForComparison(String s1, String s2)`: Compares normalized versions
  - Unit tests for various cases

**Date Parsing & Validation**:
- [ ] DateParser.java created
  - `parseDate(String input)`: Supports multiple date formats
  - `isValidDate(LocalDate date)`: Validates date ranges
  - Unit tests for various formats (DD/MM/YYYY, MM-DD-YYYY, etc.)

**Amount/Currency Parsing**:
- [ ] AmountParser.java created
  - `parseAmount(String input)`: Handles ₹, commas, decimals
  - `parseAmount(String input, Currency currency)`: Currency-aware parsing
  - Unit tests for various amount formats

**Claim ID Generation**:
- [ ] ClaimIdGenerator.java created
  - `generateClaimId()`: Generates unique CLM-YYYY-XXXXXX format
  - Thread-safe implementation
  - Unit tests for uniqueness

**JSON Building**:
- [ ] JsonBuilder.java created
  - `buildClaimJson(Claim, ClaimFormData, ...)`: Builds complete JSONB
  - Supports serialization to database
  - Unit tests for structure

### 4.2 Example Implementation

```java
public class StringNormalizer {
    public static String normalize(String input) {
        if (input == null || input.isEmpty()) return "";
        return input.trim().toLowerCase().replaceAll("\\s+", " ");
    }
    
    public static boolean namesMatch(String name1, String name2) {
        return normalize(name1).equals(normalize(name2));
    }
}
```

### 4.3 Checkpoint

- [ ] All utility classes compile
- [ ] All utility tests pass (>85% coverage)
- [ ] Normalization consistent
- [ ] Claim ID generation verified as unique
- [ ] JSON structure valid

---

## PHASE 5: EXCEPTION HANDLING & VALIDATION

**Duration**: 1-2 days
**Depends On**: Phase 3
**Status**: Cross-cutting concern

### 5.1 Deliverables

**Custom Exceptions**:
- [ ] ClaimProcessingException (base exception)
- [ ] DocumentValidationException
- [ ] OCRException
- [ ] ExtractionException
- [ ] RuleEngineException
- [ ] PdfGenerationException

**Global Exception Handler**:
- [ ] GlobalExceptionHandler.java created
- [ ] @ControllerAdvice annotation used
- [ ] Handles all custom exceptions
- [ ] Formats error responses consistently
- [ ] Returns correct HTTP status codes

**Validation Utilities**:
- [ ] DocumentValidator.java
  - `validateDocuments(List<File> files)`: Checks exactly 2 files, types, sizes
  - Throws DocumentValidationException on error

**Aspect/Interceptor** (Optional):
- [ ] RequestValidationInterceptor (if using)
- [ ] LoggingInterceptor for audit trail

### 5.2 Example Global Exception Handler

```java
@ControllerAdvice
public class GlobalExceptionHandler {
    
    @ExceptionHandler(DocumentValidationException.class)
    public ResponseEntity<ErrorResponse> handleDocumentValidation(
            DocumentValidationException ex, HttpServletRequest request) {
        ErrorResponse error = new ErrorResponse(
            LocalDateTime.now(),
            HttpStatus.BAD_REQUEST.value(),
            "DOCUMENT_VALIDATION_FAILED",
            ex.getMessage(),
            ex.getDetails()
        );
        return ResponseEntity.badRequest().body(error);
    }
}
```

### 5.3 Checkpoint

- [ ] All exceptions compile
- [ ] Global exception handler registers
- [ ] Error responses formatted correctly
- [ ] HTTP status codes correct
- [ ] Unit tests pass

---

## PHASE 6: OCR & DOCUMENT PROCESSING

**Duration**: 3-4 days
**Depends On**: Phase 4, Phase 5
**Status**: Core processing

### 6.1 Deliverables

**OCR Abstraction Layer**:
- [ ] OCRProcessor.java interface created
  - `processDocument(File file)`: Returns raw extracted text

**PDF Text Extractor**:
- [ ] PDFTextExtractor.java created (implements OCRProcessor)
  - Uses Apache PDFBox to extract text
  - Handles extractable text PDFs
  - Logs exceptions appropriately
  - Unit tests with sample PDF

**Tesseract OCR Processor**:
- [ ] TesseractOCRProcessor.java created (implements OCRProcessor)
  - Uses Tesseract for image-based OCR
  - Converts PDF to images if needed
  - Handles Tesseract availability
  - Fallback error handling
  - Unit tests with sample scanned PDF

**OCR Service**:
- [ ] OCRService.java created
  - `processDocument(File file, DocumentType type)`: Routes to appropriate processor
  - Detects text availability
  - Falls back to OCR if needed
  - Stores raw OCR text in Document entity
  - Comprehensive error handling
  - Unit tests with various PDF types

**Document Storage**:
- [ ] FileStorage interface created
- [ ] LocalFileStorage implementation (stores in local directory)
- [ ] Abstract path handling
- [ ] Unit tests for file operations

### 6.2 Example OCR Service Flow

```java
@Service
public class OCRService {
    
    public String processDocument(File file, DocumentType type) {
        try {
            // Try PDF text extraction first
            String text = pdfTextExtractor.processDocument(file);
            if (text != null && !text.trim().isEmpty()) {
                return text;
            }
            
            // Fall back to Tesseract OCR
            return tesseractProcessor.processDocument(file);
        } catch (Exception e) {
            throw new OCRException("Failed to process document", e);
        }
    }
}
```

### 6.3 Checkpoint

- [ ] PDFBox dependency added and working
- [ ] Tesseract installed in Docker container
- [ ] Text extraction from native PDFs works
- [ ] OCR from scanned PDFs works
- [ ] Error handling comprehensive
- [ ] All tests pass with sample documents

---

## PHASE 7: DATA EXTRACTION SERVICES

**Duration**: 3-4 days
**Depends On**: Phase 6
**Status**: Core processing

### 7.1 Deliverables

**Extraction Abstraction**:
- [ ] DocumentExtractor<T> interface created
  - `extractData(String ocrText)`: Parses OCR text and returns typed object

**Claim Form Extractor**:
- [ ] ClaimFormExtractor.java created (implements DocumentExtractor)
  - Extracts: Policy Number, Policy ID, Customer Name, Carrier Name, Policy Name, Patient Name, Hospital Name, Admission Date, Discharge Date, Claimed Amount, Claim Type
  - Uses pattern matching and keyword search
  - Normalizes values
  - Stores both raw and normalized
  - Comprehensive unit tests

**Discharge Summary Extractor**:
- [ ] DischargeSummaryExtractor.java created
  - Extracts: Patient Name, Hospital Name, Admission Date, Discharge Date, Diagnosis
  - Identifies discharge summary section in combined PDF
  - Unit tests with sample discharge summary

**Hospital Bill Extractor**:
- [ ] HospitalBillExtractor.java created
  - Extracts: Patient Name, Hospital Name, Bill Number, Bill Date, Total Bill Amount
  - Identifies hospital bill section in combined PDF
  - Unit tests with sample hospital bill

**Extraction Service**:
- [ ] ExtractionService.java created
  - Orchestrates all three extractors
  - Routes Combined PDF to both discharge and bill extractors
  - Handles extraction failures
  - Stores extracted data in database
  - Unit and integration tests

### 7.2 Example Extractor

```java
@Component
public class ClaimFormExtractor implements DocumentExtractor<ClaimFormData> {
    
    @Override
    public ClaimFormData extractData(String ocrText) {
        ClaimFormData data = new ClaimFormData();
        
        // Extract using pattern matching
        Pattern policyPattern = Pattern.compile("Policy Number[:\\s]+(\\w+)");
        Matcher matcher = policyPattern.matcher(ocrText);
        if (matcher.find()) {
            data.setPolicyNumber(matcher.group(1).trim());
        }
        
        // Extract and normalize names
        String patientName = extractPatientName(ocrText);
        data.setPatientName(patientName);
        data.setPatientNameNormalized(StringNormalizer.normalize(patientName));
        
        return data;
    }
    
    private String extractPatientName(String text) {
        // Implementation
    }
}
```

### 7.3 Checkpoint

- [ ] All extractors compile
- [ ] All extractors have unit tests
- [ ] Extraction accuracy tested with samples
- [ ] Normalization consistent
- [ ] Combined PDF split correctly
- [ ] Database storage verified

---

## PHASE 8: RULE ENGINE IMPLEMENTATION

**Duration**: 4-5 days
**Depends On**: Phase 5, Phase 7
**Status**: Core business logic

### 8.1 Deliverables

**Rule Abstraction**:
- [ ] ClaimRule.java interface created
  - `String getRuleId()`
  - `String getRuleName()`
  - `RuleResult evaluate(ClaimContext context)`

**Claim Context**:
- [ ] ClaimContext.java created
  - Holds all claim data needed for rule evaluation
  - Immutable / thread-safe design
  - Access methods for all data types

**Rule Result**:
- [ ] RuleResult.java created
  - Stores rule evaluation outcome
  - Includes pass/trigger/outcome/reason

**10 Rule Implementations** (One class per rule):
- [ ] Rule01ClaimFormMissing.java
- [ ] Rule02CombinedDocumentMissing.java
- [ ] Rule03PolicyInactive.java
- [ ] Rule04PolicyNumberMissing.java
- [ ] Rule05PatientNameMismatch.java
- [ ] Rule06HospitalNameMismatch.java
- [ ] Rule07DateMismatch.java
- [ ] Rule08ClaimedAmountExceedsBill.java
- [ ] Rule09HighClaimAmount.java (with configurable threshold)
- [ ] Rule10DuplicateClaim.java

**Claim Rule Engine**:
- [ ] ClaimRuleEngine.java created
  - Orchestrates all 10 rules
  - Evaluates each rule in sequence
  - Collects all RuleResult objects
  - Stores results in database
  - Unit tests for each rule
  - Integration tests for rule combinations

**Rule Factory** (Optional):
- [ ] RuleFactory.java created
  - Returns list of all rules
  - Supports dependency injection

### 8.2 Example Rule Implementation

```java
@Component
public class Rule03PolicyInactive implements ClaimRule {
    
    @Override
    public String getRuleId() { return "RULE-03"; }
    
    @Override
    public String getRuleName() { return "Policy Inactive on Admission Date"; }
    
    @Override
    public RuleResult evaluate(ClaimContext context) {
        ClaimFormData formData = context.getFormData();
        Policy policy = context.getPolicy();
        LocalDate admissionDate = formData.getAdmissionDate();
        
        boolean isActive = admissionDate.isBefore(policy.getPolicyEndDate())
                        && admissionDate.isAfter(policy.getPolicyStartDate());
        
        return new RuleResult(
            getRuleId(),
            getRuleName(),
            isActive,
            !isActive,
            isActive ? RuleOutcome.APPROVED : RuleOutcome.REJECTED,
            isActive ? "Policy active on admission date" : "Policy inactive"
        );
    }
}
```

### 8.3 Unit Test Example

```java
@Test
void testRule03PolicyInactive() {
    // Setup policy that expires before admission date
    Policy policy = new Policy();
    policy.setPolicyStartDate(LocalDate.of(2025, 1, 1));
    policy.setPolicyEndDate(LocalDate.of(2025, 12, 31)); // Expires before admission
    
    ClaimFormData formData = new ClaimFormData();
    formData.setAdmissionDate(LocalDate.of(2026, 8, 1)); // After expiration
    
    ClaimContext context = new ClaimContext(null, formData, null, null, policy, null);
    
    Rule03PolicyInactive rule = new Rule03PolicyInactive();
    RuleResult result = rule.evaluate(context);
    
    assertEquals("RULE-03", result.getRuleId());
    assertFalse(result.isPassed());
    assertTrue(result.isTriggered());
    assertEquals(RuleOutcome.REJECTED, result.getOutcome());
}
```

### 8.4 Checkpoint

- [ ] All 10 rules compile
- [ ] Each rule has unit tests (100% coverage)
- [ ] Each rule has integration tests
- [ ] Rule evaluation produces correct outcomes
- [ ] RuleResult storage verified
- [ ] Rule orchestration verified

---

## PHASE 9: DECISION ENGINE

**Duration**: 2 days
**Depends On**: Phase 8
**Status**: Core business logic

### 9.1 Deliverables

**Decision Service**:
- [ ] DecisionService.java created
  - `determineDecision(ClaimContext context, List<RuleResult> results)`: Applies priority logic
  - REJECTED > NEEDS_MANUAL_REVIEW > APPROVED
  - Collects triggered rule IDs
  - Generates decision reason
  - Stores ClaimDecision in database
  - Unit tests for all priority scenarios

**Decision Scenarios** (Test Cases):
- [ ] All rules pass → APPROVED
- [ ] RULE-03 triggers (REJECTED) → REJECTED
- [ ] RULE-05 triggers (MANUAL) → NEEDS_MANUAL_REVIEW
- [ ] RULE-03 + RULE-09 trigger → REJECTED
- [ ] RULE-05 + RULE-09 trigger → NEEDS_MANUAL_REVIEW

### 9.2 Example Decision Logic

```java
@Service
public class DecisionService {
    
    public ClaimDecision determineDecision(List<RuleResult> ruleResults) {
        // Priority: REJECTED > MANUAL > APPROVED
        boolean hasRejection = ruleResults.stream()
            .anyMatch(r -> r.getOutcome() == RuleOutcome.REJECTED);
        
        if (hasRejection) {
            return new ClaimDecision(
                RuleOutcome.REJECTED,
                extractTriggeredRuleIds(ruleResults),
                "Claim rejected due to rule violations"
            );
        }
        
        boolean hasManualReview = ruleResults.stream()
            .anyMatch(r -> r.getOutcome() == RuleOutcome.NEEDS_MANUAL_REVIEW);
        
        if (hasManualReview) {
            return new ClaimDecision(
                RuleOutcome.NEEDS_MANUAL_REVIEW,
                extractTriggeredRuleIds(ruleResults),
                "Claim requires manual underwriter review"
            );
        }
        
        return new ClaimDecision(
            RuleOutcome.APPROVED,
            new ArrayList<>(),
            "All mandatory validation rules passed"
        );
    }
}
```

### 9.3 Checkpoint

- [ ] Decision service compiles
- [ ] All 5+ decision scenarios tested
- [ ] Priority logic verified
- [ ] Decision stored in database
- [ ] All tests pass

---

## PHASE 10: CLAIM SERVICE & ORCHESTRATION

**Duration**: 3-4 days
**Depends On**: Phase 7, Phase 8, Phase 9
**Status**: Core orchestration

### 10.1 Deliverables

**Claim Service**:
- [ ] ClaimService.java created
  - `createClaim(MultipartFile claimForm, MultipartFile combinedDoc)`: Orchestrates complete workflow
  - Step 1: Validate documents
  - Step 2: Generate claim ID
  - Step 3: Store documents
  - Step 4: OCR processing
  - Step 5: Extract structured data
  - Step 6: Evaluate rules
  - Step 7: Determine decision
  - Step 8: Build JSON representation
  - Step 9: Store complete claim in database
  - Step 10: Return response
  - Comprehensive error handling and rollback
  - Unit and integration tests

**ClaimService Additional Methods**:
- [ ] `getClaimDetails(String claimId)`: Retrieve complete claim
- [ ] `searchClaims(String claimId, String policyNumber, ClaimStatus status, Pageable)`: Search with filters
- [ ] `getAllClaims(Pageable)`: Get all claims with pagination
- [ ] `getClaimsWithStatus(ClaimStatus status, Pageable)`: Filter by status
- [ ] `updateClaimStatus(String claimId, ClaimStatus status)`: Update claim status (if allowed)

### 10.2 Example Service Method

```java
@Service
@Transactional
public class ClaimService {
    
    public ClaimResponse createClaim(MultipartFile claimForm, MultipartFile combinedDoc) {
        try {
            // 1. Validate documents
            documentService.validateDocuments(claimForm, combinedDoc);
            
            // 2. Generate claim ID
            String claimId = claimIdGenerator.generateClaimId();
            
            // 3. Create and store claim
            Claim claim = new Claim();
            claim.setClaimId(claimId);
            claim.setStatus(ClaimStatus.PROCESSING);
            claim = claimRepository.save(claim);
            
            // 4. Store documents
            List<Document> documents = documentService.storeDocuments(
                claim.getId(), claimForm, combinedDoc);
            
            // 5. Process documents
            OCRService ocr = new OCRService();
            String claimFormText = ocr.processDocument(
                new File(documents.get(0).getStoragePath()));
            String hospitalDocText = ocr.processDocument(
                new File(documents.get(1).getStoragePath()));
            
            // 6. Extract data
            ExtractionService extraction = new ExtractionService();
            ClaimFormData formData = extraction.extractFromClaimForm(claimFormText);
            DischargeSummary discharge = extraction.extractDischargeSummary(hospitalDocText);
            HospitalBill bill = extraction.extractHospitalBill(hospitalDocText);
            
            // 7. Evaluate rules
            ClaimContext context = new ClaimContext(claim, formData, discharge, bill, policy);
            List<RuleResult> ruleResults = ruleEngine.evaluateAllRules(context);
            
            // 8. Determine decision
            ClaimDecision decision = decisionService.determineDecision(ruleResults);
            
            // 9. Build JSON
            String claimJson = jsonBuilder.buildClaimJson(claim, formData, discharge, bill, decision);
            claim.setClaimJson(claimJson);
            claim.setStatus(decision.getFinalStatus());
            claim = claimRepository.save(claim);
            
            // 10. Return response
            return new ClaimResponse(claimId, decision.getFinalStatus(), "Success", claim.getProcessedDate());
        } catch (Exception e) {
            // Handle exceptions and rollback
            throw new ClaimProcessingException("Failed to process claim", e);
        }
    }
}
```

### 10.3 Checkpoint

- [ ] ClaimService compiles
- [ ] Complete workflow tested end-to-end
- [ ] Error handling and rollback verified
- [ ] All test cases pass
- [ ] Transaction management working

---

## PHASE 11: REST CONTROLLERS & API ENDPOINTS

**Duration**: 2-3 days
**Depends On**: Phase 10
**Status**: API layer

### 11.1 Deliverables

**Claim Controller**:
- [ ] ClaimController.java created
  - `POST /api/claims`: Create claim (multipart upload)
  - `GET /api/claims`: List claims with search/filter/pagination
  - `GET /api/claims/{claimId}`: Get claim details
  - `GET /api/claims/{claimId}/extracted-data`: Get extracted data
  - `GET /api/claims/{claimId}/rules`: Get rule results
  - `GET /api/claims/{claimId}/pdf`: Export claim as PDF
  - All endpoints mapped and tested
  - Request validation using @Valid
  - Swagger annotations (@Operation, @ApiResponse)

**Dashboard Controller**:
- [ ] DashboardController.java created
  - `GET /api/dashboard`: Get summary cards
  - `GET /api/dashboard/claims`: Get dashboard table data
  - Aggregations and counts
  - Swagger annotations

**Export Controller** (Optional):
- [ ] ExportController.java created (if PDF in separate controller)

**Exception Handler**:
- [ ] Already created in Phase 5, integrated here
  - Handles all exceptions thrown by controllers

### 11.2 Example Controller

```java
@RestController
@RequestMapping("/api/claims")
@CrossOrigin(origins = "http://localhost:5173")
public class ClaimController {
    
    @PostMapping
    @Operation(summary = "Create and process a new claim")
    public ResponseEntity<ClaimResponse> createClaim(
            @RequestParam("claimForm") MultipartFile claimForm,
            @RequestParam("combinedDocument") MultipartFile combinedDoc) {
        ClaimResponse response = claimService.createClaim(claimForm, combinedDoc);
        return ResponseEntity.ok(response);
    }
    
    @GetMapping
    @Operation(summary = "Get all claims with search and filter")
    public ResponseEntity<ClaimListResponse> getAllClaims(
            @RequestParam(required = false) String claimId,
            @RequestParam(required = false) String policyNumber,
            @RequestParam(defaultValue = "ALL") String status,
            @RequestParam(defaultValue = "1") int page,
            @RequestParam(defaultValue = "10") int size) {
        ClaimListResponse response = claimService.searchClaims(
            claimId, policyNumber, status, page, size);
        return ResponseEntity.ok(response);
    }
    
    @GetMapping("/{claimId}")
    @Operation(summary = "Get complete claim details")
    public ResponseEntity<ClaimDetailResponse> getClaimDetails(
            @PathVariable String claimId) {
        ClaimDetailResponse response = claimService.getClaimDetails(claimId);
        return ResponseEntity.ok(response);
    }
    
    @GetMapping("/{claimId}/pdf")
    @Operation(summary = "Export claim as PDF")
    public ResponseEntity<byte[]> exportClaimPdf(
            @PathVariable String claimId) {
        byte[] pdf = pdfService.generatePdf(claimId);
        return ResponseEntity.ok()
            .contentType(MediaType.APPLICATION_PDF)
            .header("Content-Disposition", "attachment; filename=claim-" + claimId + ".pdf")
            .body(pdf);
    }
}
```

### 11.3 Swagger Configuration

- [ ] SwaggerConfig.java created
- [ ] OpenAPI configuration set up
- [ ] API description, version, contact info
- [ ] Swagger UI accessible at `/swagger-ui.html`
- [ ] OpenAPI JSON at `/v3/api-docs`

### 11.4 Checkpoint

- [ ] All controllers compile
- [ ] All endpoints respond correctly
- [ ] Request validation works
- [ ] Error handling integrated
- [ ] Swagger documentation generated
- [ ] CORS configured for frontend
- [ ] Integration tests pass

---

## PHASE 12: PDF GENERATION SERVICE

**Duration**: 2-3 days
**Depends On**: Phase 11
**Status**: Export functionality

### 12.1 Deliverables

**PDF Service**:
- [ ] PdfService.java created
  - `generatePdf(String claimId)`: Generates complete claim decision report
  - Uses Apache PDFBox for PDF generation
  - Retrieves all claim data from database
  - Formats data for PDF layout
  - Handles formatting errors
  - Unit tests with sample data

**PDF Content Structure**:
- [ ] Header: "TPA CLAIM DECISION REPORT"
- [ ] Claim ID (prominent)
- [ ] Claim Information section
- [ ] Patient/Hospital section
- [ ] Discharge Summary section
- [ ] Hospital Bill section
- [ ] Rule Analysis table (all 10 rules)
- [ ] Final Decision section (with outcome and reason)
- [ ] Footer with generation timestamp

**PDF Styling**:
- [ ] Professional font (Arial, 11pt for body)
- [ ] Clear section headers
- [ ] Tables with borders and shading
- [ ] Consistent spacing and margins
- [ ] Enterprise color scheme (if supported by PDFBox)

### 12.2 Example PDF Service

```java
@Service
public class PdfService {
    
    public byte[] generatePdf(String claimId) throws IOException {
        // Retrieve complete claim data
        Claim claim = claimRepository.findByClaimId(claimId);
        ClaimFormData formData = claim.getFormData();
        DischargeSummary discharge = claim.getDischargeSummary();
        HospitalBill bill = claim.getHospitalBill();
        ClaimDecision decision = claim.getClaimDecision();
        List<RuleResult> rules = claim.getRuleResults();
        
        // Create PDF document
        PDDocument document = new PDDocument();
        PDPage page = new PDPage(PDRectangle.LETTER);
        document.addPage(page);
        
        PDPageContentStream content = new PDPageContentStream(document, page);
        
        // Add header
        content.setFont(PDType1Font.HELVETICA_BOLD, 18);
        content.showText("TPA CLAIM DECISION REPORT");
        
        // Add sections...
        // (Detailed PDF content building)
        
        content.close();
        
        // Convert to bytes
        ByteArrayOutputStream baos = new ByteArrayOutputStream();
        document.save(baos);
        document.close();
        
        return baos.toByteArray();
    }
}
```

### 12.3 Checkpoint

- [ ] PDF service compiles
- [ ] PDFBox dependency working
- [ ] PDFs generate without errors
- [ ] PDF content is readable
- [ ] PDF layout is professional
- [ ] Integration tests pass

---

## PHASE 13: FRONTEND IMPLEMENTATION

**Duration**: 4-5 days
**Depends On**: Phase 11 (API ready)
**Status**: UI layer

### 13.1 Deliverables

**Components**:
- [ ] Header.jsx (navigation bar, branding)
- [ ] Sidebar.jsx (navigation menu)
- [ ] PageHeader.jsx (page title, breadcrumbs)
- [ ] SummaryCard.jsx (dashboard cards)
- [ ] DataTable.jsx (reusable table component)
- [ ] StatusBadge.jsx (claim status indicator)
- [ ] UploadCard.jsx (document upload UI)
- [ ] FormSection.jsx (reusable form container)
- [ ] Modal.jsx (modal dialogs)
- [ ] LoadingIndicator.jsx (loading spinner)
- [ ] ErrorMessage.jsx (error display)
- [ ] Pagination.jsx (pagination controls)
- [ ] FilterBar.jsx (search and filter controls)
- [ ] RuleResultTable.jsx (rule evaluation display)

**Pages**:
- [ ] Dashboard.jsx (main dashboard view)
  - Summary cards
  - Claims table
  - Search and filter
  - Pagination
  - Action buttons (View, Export)

- [ ] CreateClaim.jsx (claim creation page)
  - Document upload (2 upload fields)
  - File validation
  - Processing indicator
  - Result display
  - Navigation to claim details

- [ ] ClaimDetails.jsx (claim details view)
  - Claim information card
  - Discharge summary section
  - Hospital bill section
  - Rule evaluation table
  - Final decision panel
  - Export PDF button

- [ ] NotFound.jsx (404 page)

**Services**:
- [ ] apiClient.js (Axios instance with base URL and interceptors)
- [ ] claimService.js (claim API calls)
- [ ] dashboardService.js (dashboard API calls)
- [ ] pdfService.js (PDF export functionality)

**Styling**:
- [ ] Color palette defined in CSS variables
- [ ] Responsive design for desktop/tablet/mobile
- [ ] Professional enterprise look
- [ ] Consistent spacing and typography

### 13.2 Color Palette

```css
:root {
    --primary-navy: #071642;
    --secondary-navy: #10285C;
    --coral-action: #E85A4F;
    --light-lavender: #D9D6E3;
    --page-background: #F4F5F7;
    --white: #FFFFFF;
    --border-color: #D5D7DC;
    --primary-text: #172033;
    --secondary-text: #6B7280;
    --success-color: #10B981;
    --warning-color: #F59E0B;
}
```

### 13.3 Responsive Design

**Desktop**: Full horizontal layout, multi-column forms, standard table
**Tablet**: Adjusted spacing, responsive forms
**Mobile**: Stacked cards, single-column forms, horizontal table scroll

### 13.4 Checkpoint

- [ ] All components compile in React
- [ ] Frontend starts without errors
- [ ] API calls work correctly
- [ ] Dashboard displays data
- [ ] Claim creation works
- [ ] Claim details display correctly
- [ ] PDF export works
- [ ] Responsive design verified

---

## PHASE 14: COMPREHENSIVE TESTING

**Duration**: 3-4 days
**Depends On**: Phases 6-13
**Status**: Quality assurance

### 14.1 Unit Tests

**Coverage Target**: > 80% for all services

- [ ] StringNormalizer tests (5+ test cases)
- [ ] DateParser tests (5+ test cases)
- [ ] AmountParser tests (5+ test cases)
- [ ] ClaimIdGenerator tests (3+ test cases)
- [ ] Each of 10 rules tests (100+ total test cases)
- [ ] DecisionService tests (5+ scenarios)
- [ ] OCR extractors tests (10+ test cases)
- [ ] Normalization tests (10+ test cases)

### 14.2 Integration Tests

**Database Integration**:
- [ ] Claim creation end-to-end
- [ ] Document upload and storage
- [ ] OCR and extraction
- [ ] Rule engine full evaluation
- [ ] Decision generation
- [ ] Database transaction rollback on error

**API Integration**:
- [ ] POST /api/claims (valid submission)
- [ ] POST /api/claims (missing documents)
- [ ] POST /api/claims (invalid file types)
- [ ] GET /api/claims (search, filter, pagination)
- [ ] GET /api/claims/{claimId} (claim details)
- [ ] GET /api/claims/{claimId}/pdf (PDF generation)

**Business Logic Integration**:
- [ ] Valid claim → APPROVED
- [ ] Missing Claim Form → REJECTED (RULE-01)
- [ ] Missing Combined Doc → REJECTED (RULE-02)
- [ ] Inactive policy → REJECTED (RULE-03)
- [ ] Patient mismatch → NEEDS_MANUAL_REVIEW (RULE-05)
- [ ] Multiple rules trigger → Priority honored

### 14.3 Frontend Tests

- [ ] Component rendering tests (React Testing Library)
- [ ] Form submission tests
- [ ] API integration tests
- [ ] Responsive design verification
- [ ] Error handling tests

### 14.4 Sample Test Data

- [ ] Create 10+ test claims in database
- [ ] Mix of APPROVED, REJECTED, NEEDS_MANUAL_REVIEW
- [ ] Various rule trigger combinations
- [ ] Edge cases (max amounts, unusual dates, etc.)

### 14.5 Test Execution

```bash
# Backend tests
mvn test

# Frontend tests
npm test

# All tests with coverage
mvn test --coverage
npm test --coverage
```

### 14.6 Checkpoint

- [ ] Unit test pass rate > 95%
- [ ] Integration test pass rate 100%
- [ ] Code coverage > 80%
- [ ] No critical bugs found
- [ ] Performance acceptable

---

## PHASE 15: DOCKER & DEPLOYMENT

**Duration**: 2 days
**Depends On**: Phases 1-14
**Status**: Containerization

### 15.1 Deliverables

**Backend Dockerfile**:
- [ ] Multi-stage build for optimization
- [ ] JDK 21 base image
- [ ] Maven build stage
- [ ] Runtime stage with Spring Boot JAR
- [ ] Environment variables for configuration
- [ ] Health check endpoint configured

**Frontend Dockerfile**:
- [ ] Node base image
- [ ] npm build stage
- [ ] Nginx runtime stage
- [ ] Static files served by Nginx
- [ ] Proxy configuration for API calls

**docker-compose.yml**:
- [ ] PostgreSQL service (postgres:15-alpine)
- [ ] Backend service (Spring Boot application)
- [ ] Frontend service (Nginx)
- [ ] Environment variables for all services
- [ ] Volume mounting for PostgreSQL data
- [ ] Network configuration
- [ ] Health checks for all services

**Environment Configuration**:
- [ ] .env file with database credentials
- [ ] Application configuration externalized
- [ ] No hardcoded secrets
- [ ] Different configs for dev/prod

### 15.2 Example docker-compose.yml

```yaml
version: '3.8'

services:
  postgres:
    image: postgres:15-alpine
    environment:
      POSTGRES_DB: tpa_claim
      POSTGRES_USER: tpa_user
      POSTGRES_PASSWORD: ${DB_PASSWORD}
    volumes:
      - postgres_data:/var/lib/postgresql/data
      - ./database/schema.sql:/docker-entrypoint-initdb.d/01-schema.sql
      - ./database/data.sql:/docker-entrypoint-initdb.d/02-data.sql
    ports:
      - "5432:5432"
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U tpa_user -d tpa_claim"]
      interval: 10s
      timeout: 5s
      retries: 5

  backend:
    build:
      context: ./backend
      dockerfile: Dockerfile
    environment:
      SPRING_DATASOURCE_URL: jdbc:postgresql://postgres:5432/tpa_claim
      SPRING_DATASOURCE_USERNAME: tpa_user
      SPRING_DATASOURCE_PASSWORD: ${DB_PASSWORD}
      TESSERACT_DATAPATH: /usr/share/tesseract-ocr/4.00/tessdata
    ports:
      - "8080:8080"
    depends_on:
      postgres:
        condition: service_healthy
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost:8080/actuator/health"]
      interval: 10s
      timeout: 5s
      retries: 5

  frontend:
    build:
      context: ./frontend
      dockerfile: Dockerfile
    ports:
      - "80:80"
    environment:
      VITE_API_BASE_URL: http://backend:8080
    depends_on:
      - backend

volumes:
  postgres_data:
```

### 15.3 Deployment Instructions

```bash
# Build and start all services
docker compose up --build

# View logs
docker compose logs -f

# Stop services
docker compose down

# Clean up
docker compose down -v
```

### 15.4 Checkpoint

- [ ] Docker images build successfully
- [ ] docker-compose up starts all services
- [ ] PostgreSQL accessible from containers
- [ ] Backend application starts
- [ ] Frontend loads and connects to API
- [ ] Health checks pass
- [ ] No environment variable leaks
- [ ] All services running correctly

---

## PHASE 16: DOCUMENTATION & FINALIZATION

**Duration**: 2-3 days
**Depends On**: Phases 1-15
**Status**: Final deliverables

### 16.1 Documentation Deliverables

**README.md**:
- [ ] Project overview
- [ ] Technology stack
- [ ] Prerequisites
- [ ] Quick start guide
- [ ] Environment variables
- [ ] Database setup
- [ ] Tesseract setup
- [ ] Building and running
- [ ] API documentation link
- [ ] Testing instructions
- [ ] Troubleshooting guide

**ARCHITECTURE.md**:
- [ ] System architecture diagram
- [ ] Component interaction diagram
- [ ] Database ER diagram
- [ ] API flow diagram
- [ ] Decision engine flow

**API_DOCUMENTATION.md**:
- [ ] Complete API endpoint reference
- [ ] Request/response examples
- [ ] Error codes and handling
- [ ] Authentication (if implemented)
- [ ] Rate limiting (if applicable)

**RULE_ENGINE_DESIGN.md**:
- [ ] All 10 rules documented
- [ ] Rule evaluation logic
- [ ] Decision priority
- [ ] Test scenarios

**SETUP_GUIDE.md**:
- [ ] Step-by-step setup for Windows/Mac/Linux
- [ ] IDE configuration (IntelliJ/VS Code)
- [ ] Common issues and solutions

**CODE_QUALITY_CHECKLIST.md**:
- [ ] SOLID principles adherence
- [ ] Code review checklist
- [ ] Security guidelines
- [ ] Performance considerations

### 16.2 Final Audit Checklist

**Functional Requirements**:
- [ ] Unique Claim ID generation (CLM-YYYY-XXXXXX)
- [ ] Exactly 2 documents per claim
- [ ] Claim Form extraction
- [ ] Combined Hospital PDF processing
- [ ] Discharge Summary extraction
- [ ] Final Hospital Bill extraction
- [ ] OCR for scanned documents
- [ ] PostgreSQL storage
- [ ] JSON storage
- [ ] All 10 rules implemented
- [ ] Rule result storage
- [ ] Triggered rule IDs stored
- [ ] Decision reason stored
- [ ] Final status determination (APPROVED/REJECTED/NEEDS_MANUAL_REVIEW)
- [ ] Decision priority enforced
- [ ] Dashboard with summary cards
- [ ] Claim search by ID and policy number
- [ ] Status filtering (APPROVED/REJECTED/MANUAL_REVIEW)
- [ ] Claim details view
- [ ] PDF export with complete information
- [ ] PDF contains rule analysis
- [ ] PDF contains final decision

**Non-Functional Requirements**:
- [ ] Unit tests > 80% coverage
- [ ] Integration tests pass
- [ ] API documentation (Swagger)
- [ ] Database schema properly designed
- [ ] Indexes created for performance
- [ ] Error handling comprehensive
- [ ] Security validated (no hardcoded secrets)
- [ ] Validation on all inputs
- [ ] Docker configuration working
- [ ] Docker Compose starts all services
- [ ] Frontend responsive (desktop/tablet/mobile)
- [ ] Frontend styling matches enterprise design
- [ ] Performance acceptable

**Quality Metrics**:
- [ ] Code complexity acceptable
- [ ] No code duplication
- [ ] All files follow naming conventions
- [ ] Comments on complex logic
- [ ] No dead code
- [ ] Dependencies updated
- [ ] No known vulnerabilities

### 16.3 Requirement Compliance Report

Create compliance report documenting:

For each of 60+ requirements:
1. **Requirement**: (Original requirement text)
2. **Implementation**: (How it was implemented)
3. **Status**: IMPLEMENTED / PARTIALLY_IMPLEMENTED / NOT_IMPLEMENTED
4. **Evidence**: (Code file, test case, or screenshot)
5. **Test Result**: PASS / FAIL / NOT_TESTED

### 16.4 Sample Report Entry

| # | Requirement | Status | Evidence | Test Result |
|---|------------|--------|----------|-------------|
| 1 | Unique Claim ID generation | IMPLEMENTED | ClaimIdGenerator.java | PASS |
| 2 | Exactly 2 documents | IMPLEMENTED | DocumentValidator.java | PASS |
| 3 | RULE-01 Claim Form Missing | IMPLEMENTED | Rule01ClaimFormMissing.java | PASS |
| 4 | OCR for scanned PDFs | IMPLEMENTED | TesseractOCRProcessor.java | PASS |

### 16.5 Checkpoint

- [ ] All documentation complete
- [ ] README tested and accurate
- [ ] Architecture diagrams match implementation
- [ ] API documentation matches endpoints
- [ ] Compliance report 100% coverage
- [ ] All requirements validated
- [ ] No critical issues remaining
- [ ] Project ready for production

---

## 3. IMPLEMENTATION TIMELINE SUMMARY

| Phase | Name | Duration | Start | End |
|-------|------|----------|-------|-----|
| 1 | Environment Setup | 2 days | Week 1 | Week 1 |
| 2 | Database | 3 days | Week 1 | Week 2 |
| 3 | Enums & DTOs | 1 day | Week 2 | Week 2 |
| 4 | Utilities | 3 days | Week 2 | Week 2 |
| 5 | Exception Handling | 2 days | Week 2 | Week 3 |
| 6 | OCR & Documents | 4 days | Week 3 | Week 3 |
| 7 | Data Extraction | 4 days | Week 3 | Week 4 |
| 8 | Rule Engine | 5 days | Week 4 | Week 5 |
| 9 | Decision Engine | 2 days | Week 5 | Week 5 |
| 10 | Claim Service | 4 days | Week 5 | Week 6 |
| 11 | REST Controllers | 3 days | Week 6 | Week 6 |
| 12 | PDF Service | 3 days | Week 6 | Week 7 |
| 13 | Frontend | 5 days | Week 7 | Week 8 |
| 14 | Testing | 4 days | Week 8 | Week 8 |
| 15 | Docker | 2 days | Week 9 | Week 9 |
| 16 | Documentation | 3 days | Week 9 | Week 9 |
| **Total** | | **49 days** | | **9 weeks** |

**Estimated Project Duration**: 8-12 weeks (depending on parallel execution and team size)

---

## 4. QUALITY GATES

**Before Moving to Next Phase**:
1. ✅ Current phase code compiles
2. ✅ Unit tests pass
3. ✅ No critical issues
4. ✅ Code review approved
5. ✅ Integration with previous phases verified

**Before Final Release**:
1. ✅ All 60+ requirements verified
2. ✅ All unit tests pass (> 80% coverage)
3. ✅ All integration tests pass
4. ✅ No critical or high-priority bugs
5. ✅ Performance acceptable
6. ✅ Security audit passed
7. ✅ Documentation complete
8. ✅ Docker deployment successful

---

**END OF DEVELOPMENT PLAN**

**Next Steps**: 
1. Begin PHASE 1: Environment Setup
2. Follow checklist items
3. Validate each checkpoint before proceeding
4. Document any deviations from plan
5. Keep requirement documentation synchronized with implementation

