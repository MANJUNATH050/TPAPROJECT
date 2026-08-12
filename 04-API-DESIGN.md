# TPA INSURANCE CLAIM PROCESSING SYSTEM
## REST API DESIGN & SPECIFICATION

---

## 1. API OVERVIEW

**Base URL**: `http://localhost:8080/api` (Development)
**API Version**: v1
**Format**: JSON
**Authentication**: To be implemented in Phase 2
**CORS**: Enabled for `http://localhost:5173` (Frontend dev server)

---

## 2. ERROR RESPONSE STANDARD

All error responses follow this format:

```json
{
  "timestamp": "2026-08-11T10:30:45.123Z",
  "status": 400,
  "errorCode": "INVALID_DOCUMENTS",
  "message": "Exactly two required documents must be uploaded.",
  "details": [
    "Document 1 (Claim Form) is missing",
    "Document 2 (Combined Hospital PDF) is present but invalid"
  ]
}
```

**Error Status Codes**:
- `400 Bad Request`: Validation error, malformed request
- `404 Not Found`: Resource not found
- `409 Conflict`: Business logic conflict (e.g., duplicate claim ID)
- `422 Unprocessable Entity`: Validation failed with details
- `500 Internal Server Error`: Server error

**Common Error Codes**:
```
INVALID_DOCUMENTS
DOCUMENT_VALIDATION_FAILED
INVALID_FILE_TYPE
FILE_TOO_LARGE
CLAIM_NOT_FOUND
OCR_PROCESSING_FAILED
EXTRACTION_FAILED
RULE_ENGINE_ERROR
DECISION_ERROR
PDF_GENERATION_ERROR
DATABASE_ERROR
INVALID_POLICY
```

---

## 3. CLAIM CREATION & PROCESSING

### 3.1 CREATE CLAIM (Upload Documents)

**Endpoint**: `POST /api/claims`

**Content-Type**: `multipart/form-data`

**Request Parameters**:
| Name | Type | Required | Description |
|------|------|----------|-------------|
| claimForm | File (PDF/JPG/PNG) | Yes | Claim Form document (max 25MB) |
| combinedDocument | File (PDF/JPG/PNG) | Yes | Combined Hospital PDF (max 25MB) |

**Request Example**:
```bash
curl -X POST http://localhost:8080/api/claims \
  -F "claimForm=@claim_form.pdf" \
  -F "combinedDocument=@hospital_docs.pdf"
```

**Response (200 OK)**:
```json
{
  "success": true,
  "claimId": "CLM-2026-000001",
  "status": "APPROVED",
  "message": "Claim processed successfully",
  "processingDuration": "3.45s",
  "details": {
    "documentsProcessed": 2,
    "ocrCompleted": true,
    "extractionCompleted": true,
    "rulesEvaluated": 10,
    "decisionMade": true
  }
}
```

**Response (202 Accepted - Async Processing)**:
```json
{
  "success": true,
  "claimId": "CLM-2026-000001",
  "status": "PROCESSING",
  "message": "Claim submitted for processing",
  "trackingUrl": "/api/claims/CLM-2026-000001"
}
```

**Response (400 Bad Request)**:
```json
{
  "timestamp": "2026-08-11T10:30:45.123Z",
  "status": 400,
  "errorCode": "INVALID_DOCUMENTS",
  "message": "Exactly two required documents must be uploaded.",
  "details": [
    "Only 1 document provided, expected exactly 2"
  ]
}
```

**Response (422 Unprocessable Entity)**:
```json
{
  "timestamp": "2026-08-11T10:30:45.123Z",
  "status": 422,
  "errorCode": "DOCUMENT_VALIDATION_FAILED",
  "message": "Document validation failed",
  "details": [
    "Claim Form file size is 0 bytes (invalid)",
    "Combined Document is corrupt or unreadable"
  ]
}
```

**Processing Steps**:
1. Validate both documents present
2. Validate file types (PDF/JPG/PNG)
3. Validate file sizes (1 byte - 25 MB each)
4. Validate files are readable and not corrupt
5. Generate unique Claim ID
6. Store documents
7. Extract text via OCR
8. Extract structured data
9. Evaluate all 10 rules
10. Determine final decision
11. Generate JSON representation
12. Return response with results

---

### 3.2 GET ALL CLAIMS (with Search & Filter)

**Endpoint**: `GET /api/claims`

**Query Parameters**:
| Name | Type | Required | Default | Description |
|------|------|----------|---------|-------------|
| claimId | String | No | | Search by claim ID (partial match) |
| policyNumber | String | No | | Search by policy number (partial match) |
| status | String | No | ALL | Filter: ALL, APPROVED, REJECTED, NEEDS_MANUAL_REVIEW |
| page | Integer | No | 1 | Page number (1-indexed) |
| size | Integer | No | 10 | Results per page (max 100) |
| sortBy | String | No | createdDate | Sort field: claimId, createdDate, processedDate, status |
| sortOrder | String | No | DESC | ASC or DESC |

**Request Example**:
```bash
GET /api/claims?claimId=CLM-2026&status=APPROVED&page=1&size=10&sortBy=createdDate&sortOrder=DESC
```

**Response (200 OK)**:
```json
{
  "success": true,
  "data": {
    "content": [
      {
        "claimId": "CLM-2026-000001",
        "policyNumber": "POL-2024-001",
        "customerName": "John Doe",
        "carrierName": "MediCare Insurance",
        "policyName": "Premium Health Plus",
        "claimCreatedDate": "2026-08-11T08:30:00Z",
        "claimProcessedDate": "2026-08-11T08:33:45Z",
        "status": "APPROVED",
        "reason": "All validation rules passed successfully"
      },
      {
        "claimId": "CLM-2026-000002",
        "policyNumber": "POL-2024-002",
        "customerName": "Jane Smith",
        "carrierName": "HealthFirst Corp",
        "policyName": "Family Care Coverage",
        "claimCreatedDate": "2026-08-11T09:00:00Z",
        "claimProcessedDate": "2026-08-11T09:05:30Z",
        "status": "NEEDS_MANUAL_REVIEW",
        "reason": "Claim amount exceeds high-value threshold"
      }
    ],
    "pagination": {
      "currentPage": 1,
      "pageSize": 10,
      "totalElements": 2,
      "totalPages": 1
    }
  }
}
```

**Response (200 - Empty Results)**:
```json
{
  "success": true,
  "data": {
    "content": [],
    "pagination": {
      "currentPage": 1,
      "pageSize": 10,
      "totalElements": 0,
      "totalPages": 0
    }
  },
  "message": "No claims found matching the criteria"
}
```

---

### 3.3 GET CLAIM DETAILS

**Endpoint**: `GET /api/claims/{claimId}`

**Path Parameters**:
| Name | Type | Description |
|------|------|-------------|
| claimId | String | Claim ID (e.g., CLM-2026-000001) |

**Request Example**:
```bash
GET /api/claims/CLM-2026-000001
```

**Response (200 OK)**:
```json
{
  "success": true,
  "claimId": "CLM-2026-000001",
  "claimInformation": {
    "policyNumber": "POL-2024-001",
    "policyId": "PID-001",
    "customerName": "John Doe",
    "carrierName": "MediCare Insurance",
    "policyName": "Premium Health Plus",
    "claimType": "REIMBURSEMENT",
    "claimedAmount": 45000,
    "claimCreatedDate": "2026-08-11T08:30:00Z",
    "claimProcessedDate": "2026-08-11T08:33:45Z"
  },
  "patientInformation": {
    "patientName": "John Doe",
    "hospitalName": "Apollo Hospitals",
    "admissionDate": "2026-08-01",
    "dischargeDate": "2026-08-10"
  },
  "dischargeSummary": {
    "patientName": "John Doe",
    "hospitalName": "Apollo Hospitals",
    "admissionDate": "2026-08-01",
    "dischargeDate": "2026-08-10",
    "diagnosis": "Acute myocardial infarction"
  },
  "hospitalBill": {
    "patientName": "John Doe",
    "hospitalName": "Apollo Hospitals",
    "billNumber": "BILL-2026-001",
    "billDate": "2026-08-11",
    "totalBillAmount": 47000
  },
  "ruleResults": [
    {
      "ruleId": "RULE-01",
      "ruleName": "Claim Form Missing",
      "passed": true,
      "triggered": false,
      "status": "PASSED",
      "reason": "Claim form document is present"
    },
    {
      "ruleId": "RULE-02",
      "ruleName": "Combined Document Missing",
      "passed": true,
      "triggered": false,
      "status": "PASSED",
      "reason": "Combined hospital document is present"
    },
    {
      "ruleId": "RULE-03",
      "ruleName": "Policy Inactive on Admission Date",
      "passed": true,
      "triggered": false,
      "status": "PASSED",
      "reason": "Policy was active on admission date 2026-08-01"
    },
    {
      "ruleId": "RULE-04",
      "ruleName": "Policy Number Missing",
      "passed": true,
      "triggered": false,
      "status": "PASSED",
      "reason": "Policy number POL-2024-001 is present"
    },
    {
      "ruleId": "RULE-05",
      "ruleName": "Patient Name Mismatch",
      "passed": true,
      "triggered": false,
      "status": "PASSED",
      "reason": "Patient names match across all documents"
    },
    {
      "ruleId": "RULE-06",
      "ruleName": "Hospital Name Mismatch",
      "passed": true,
      "triggered": false,
      "status": "PASSED",
      "reason": "Hospital names match across all documents"
    },
    {
      "ruleId": "RULE-07",
      "ruleName": "Admission/Discharge Date Mismatch",
      "passed": true,
      "triggered": false,
      "status": "PASSED",
      "reason": "Dates match across all documents"
    },
    {
      "ruleId": "RULE-08",
      "ruleName": "Claimed Amount > Total Bill Amount",
      "passed": true,
      "triggered": false,
      "status": "PASSED",
      "reason": "Claimed amount ₹45,000 is less than bill ₹47,000"
    },
    {
      "ruleId": "RULE-09",
      "ruleName": "High Claim Amount",
      "passed": false,
      "triggered": true,
      "status": "TRIGGERED",
      "reason": "Claimed amount ₹45,000 is below threshold ₹50,000"
    },
    {
      "ruleId": "RULE-10",
      "ruleName": "Possible Duplicate Claim",
      "passed": true,
      "triggered": false,
      "status": "PASSED",
      "reason": "No duplicate claim found"
    }
  ],
  "finalDecision": {
    "status": "APPROVED",
    "triggeredRuleIds": [],
    "decisionReason": "All mandatory validation rules passed successfully. Claim is approved for processing.",
    "decisionDate": "2026-08-11T08:33:45Z"
  },
  "documents": [
    {
      "documentId": "DOC-001",
      "documentType": "CLAIM_FORM",
      "fileName": "claim_form.pdf",
      "fileType": "PDF",
      "fileSize": 245632,
      "uploadDate": "2026-08-11T08:30:00Z",
      "processingStatus": "COMPLETED"
    },
    {
      "documentId": "DOC-002",
      "documentType": "COMBINED_HOSPITAL_DOCUMENT",
      "fileName": "hospital_docs.pdf",
      "fileType": "PDF",
      "fileSize": 1245632,
      "uploadDate": "2026-08-11T08:30:10Z",
      "processingStatus": "COMPLETED"
    }
  ]
}
```

**Response (404 Not Found)**:
```json
{
  "timestamp": "2026-08-11T10:30:45.123Z",
  "status": 404,
  "errorCode": "CLAIM_NOT_FOUND",
  "message": "Claim CLM-2026-000999 not found"
}
```

---

### 3.4 GET EXTRACTED DATA

**Endpoint**: `GET /api/claims/{claimId}/extracted-data`

**Request Example**:
```bash
GET /api/claims/CLM-2026-000001/extracted-data
```

**Response (200 OK)**:
```json
{
  "success": true,
  "claimId": "CLM-2026-000001",
  "claimFormData": {
    "policyNumber": "POL-2024-001",
    "policyId": "PID-001",
    "customerName": "John Doe",
    "carrierName": "MediCare Insurance",
    "policyName": "Premium Health Plus",
    "patientName": "John Doe",
    "patientNameNormalized": "john doe",
    "hospitalName": "Apollo Hospitals",
    "hospitalNameNormalized": "apollo hospitals",
    "admissionDate": "2026-08-01",
    "dischargeDate": "2026-08-10",
    "claimedAmount": 45000,
    "claimType": "REIMBURSEMENT",
    "rawExtractedData": {
      "ocr_text": "CLAIM FORM...",
      "extraction_timestamp": "2026-08-11T08:30:30Z",
      "confidence_score": 0.95
    }
  },
  "dischargeSummaryData": {
    "patientName": "John Doe",
    "patientNameNormalized": "john doe",
    "hospitalName": "Apollo Hospitals",
    "hospitalNameNormalized": "apollo hospitals",
    "admissionDate": "2026-08-01",
    "dischargeDate": "2026-08-10",
    "diagnosis": "Acute myocardial infarction",
    "rawExtractedData": {
      "ocr_text": "DISCHARGE SUMMARY...",
      "extraction_timestamp": "2026-08-11T08:30:45Z"
    }
  },
  "hospitalBillData": {
    "patientName": "John Doe",
    "patientNameNormalized": "john doe",
    "hospitalName": "Apollo Hospitals",
    "hospitalNameNormalized": "apollo hospitals",
    "billNumber": "BILL-2026-001",
    "billDate": "2026-08-11",
    "totalBillAmount": 47000,
    "rawExtractedData": {
      "ocr_text": "FINAL HOSPITAL BILL...",
      "extraction_timestamp": "2026-08-11T08:31:00Z"
    }
  }
}
```

---

### 3.5 GET RULE RESULTS

**Endpoint**: `GET /api/claims/{claimId}/rules`

**Request Example**:
```bash
GET /api/claims/CLM-2026-000001/rules
```

**Response (200 OK)**:
```json
{
  "success": true,
  "claimId": "CLM-2026-000001",
  "ruleResults": [
    {
      "ruleId": "RULE-01",
      "ruleName": "Claim Form Missing",
      "passed": true,
      "triggered": false,
      "outcome": "APPROVED",
      "reason": "Claim form document is present",
      "evaluatedDate": "2026-08-11T08:33:00Z"
    },
    {
      "ruleId": "RULE-02",
      "ruleName": "Combined Document Missing",
      "passed": true,
      "triggered": false,
      "outcome": "APPROVED",
      "reason": "Combined hospital document is present",
      "evaluatedDate": "2026-08-11T08:33:00Z"
    },
    {
      "ruleId": "RULE-03",
      "ruleName": "Policy Inactive on Admission Date",
      "passed": true,
      "triggered": false,
      "outcome": "APPROVED",
      "reason": "Policy POL-2024-001 was active on 2026-08-01",
      "evaluatedDate": "2026-08-11T08:33:01Z"
    },
    {
      "ruleId": "RULE-04",
      "ruleName": "Policy Number Missing",
      "passed": true,
      "triggered": false,
      "outcome": "APPROVED",
      "reason": "Policy number is provided",
      "evaluatedDate": "2026-08-11T08:33:01Z"
    },
    {
      "ruleId": "RULE-05",
      "ruleName": "Patient Name Mismatch",
      "passed": true,
      "triggered": false,
      "outcome": "APPROVED",
      "reason": "Patient names match across documents",
      "evaluatedDate": "2026-08-11T08:33:02Z"
    },
    {
      "ruleId": "RULE-06",
      "ruleName": "Hospital Name Mismatch",
      "passed": true,
      "triggered": false,
      "outcome": "APPROVED",
      "reason": "Hospital names match across documents",
      "evaluatedDate": "2026-08-11T08:33:02Z"
    },
    {
      "ruleId": "RULE-07",
      "ruleName": "Admission/Discharge Date Mismatch",
      "passed": true,
      "triggered": false,
      "outcome": "APPROVED",
      "reason": "Dates match between claim form and discharge summary",
      "evaluatedDate": "2026-08-11T08:33:03Z"
    },
    {
      "ruleId": "RULE-08",
      "ruleName": "Claimed Amount > Total Bill Amount",
      "passed": true,
      "triggered": false,
      "outcome": "APPROVED",
      "reason": "Claimed ₹45,000 < Bill ₹47,000",
      "evaluatedDate": "2026-08-11T08:33:03Z"
    },
    {
      "ruleId": "RULE-09",
      "ruleName": "High Claim Amount",
      "passed": false,
      "triggered": true,
      "outcome": "NEEDS_MANUAL_REVIEW",
      "reason": "Claimed amount ₹45,000 exceeds threshold ₹50,000",
      "evaluatedDate": "2026-08-11T08:33:04Z"
    },
    {
      "ruleId": "RULE-10",
      "ruleName": "Possible Duplicate Claim",
      "passed": true,
      "triggered": false,
      "outcome": "APPROVED",
      "reason": "No duplicate found with same policy, patient, hospital, and admission date",
      "evaluatedDate": "2026-08-11T08:33:04Z"
    }
  ],
  "summary": {
    "totalRulesEvaluated": 10,
    "passedCount": 9,
    "failedCount": 1,
    "triggeredCount": 1,
    "rejectionRules": [],
    "manualReviewRules": ["RULE-09"],
    "finalStatus": "NEEDS_MANUAL_REVIEW"
  }
}
```

---

### 3.6 EXPORT CLAIM AS PDF

**Endpoint**: `GET /api/claims/{claimId}/pdf`

**Request Example**:
```bash
GET /api/claims/CLM-2026-000001/pdf

# Response will have Content-Disposition: attachment; filename="claim-CLM-2026-000001.pdf"
```

**Response (200 OK)**:
- Returns PDF file as binary stream
- Content-Type: `application/pdf`
- Content-Disposition: `attachment; filename="claim-CLM-2026-000001.pdf"`

**Response (404 Not Found)**:
```json
{
  "timestamp": "2026-08-11T10:30:45.123Z",
  "status": 404,
  "errorCode": "CLAIM_NOT_FOUND",
  "message": "Claim CLM-2026-000001 not found"
}
```

**Response (500 Internal Server Error)**:
```json
{
  "timestamp": "2026-08-11T10:30:45.123Z",
  "status": 500,
  "errorCode": "PDF_GENERATION_ERROR",
  "message": "Failed to generate PDF for claim CLM-2026-000001",
  "details": ["Underlying error details"]
}
```

---

## 4. DASHBOARD ENDPOINTS

### 4.1 GET DASHBOARD SUMMARY

**Endpoint**: `GET /api/dashboard`

**Request Example**:
```bash
GET /api/dashboard
```

**Response (200 OK)**:
```json
{
  "success": true,
  "summary": {
    "totalClaims": 15,
    "approvedCount": 8,
    "rejectedCount": 3,
    "needsManualReviewCount": 4
  },
  "trends": {
    "last7Days": {
      "created": 5,
      "processed": 5
    },
    "last30Days": {
      "created": 12,
      "processed": 10
    }
  }
}
```

---

### 4.2 GET DASHBOARD CLAIMS TABLE

**Endpoint**: `GET /api/dashboard/claims`

**Query Parameters**:
Same as `GET /api/claims`

**Response (200 OK)**:
```json
{
  "success": true,
  "data": {
    "content": [
      {
        "action": "VIEW|EXPORT",
        "claimId": "CLM-2026-000001",
        "policyNumber": "POL-2024-001",
        "customerName": "John Doe",
        "carrierName": "MediCare Insurance",
        "policyName": "Premium Health Plus",
        "claimCreatedDate": "2026-08-11T08:30:00Z",
        "claimProcessedDate": "2026-08-11T08:33:45Z",
        "status": "APPROVED",
        "reason": "All validation rules passed"
      }
    ],
    "pagination": {
      "currentPage": 1,
      "pageSize": 10,
      "totalElements": 15,
      "totalPages": 2
    }
  }
}
```

---

## 5. HTTP STATUS CODE MAPPING

| Code | Scenario | Handling |
|------|----------|----------|
| 200 | Successful GET/POST | Process response data |
| 201 | Resource created | Process created resource |
| 202 | Async processing | Poll or wait for completion |
| 400 | Bad request/validation error | Show error message, fix input |
| 404 | Resource not found | Show 404 page or error |
| 409 | Business conflict | Show conflict error |
| 422 | Unprocessable entity | Show validation errors |
| 500 | Server error | Show generic error, retry |
| 503 | Service unavailable | Show offline message |

---

## 6. REQUEST/RESPONSE VALIDATION

### 6.1 FILE UPLOAD VALIDATION

**Validations Before Processing**:
1. Both files must be present
2. File types: PDF, JPG, or PNG
3. File size: 1 byte to 25 MB
4. Files must be readable
5. PDF files must not be corrupted
6. OCR text extraction must succeed

### 6.2 FIELD VALIDATION

**Claim Form Fields**:
- Policy Number: Required, non-empty string
- Patient Name: Required, non-empty string
- Hospital Name: Required, non-empty string
- Admission Date: Valid date format
- Discharge Date: Valid date format, >= Admission Date
- Claimed Amount: Positive numeric value

**Dates**:
- Format: ISO 8601 (YYYY-MM-DD)
- Admission Date <= Discharge Date
- Dates within reasonable range (past 5 years)

**Amounts**:
- Format: Positive decimal (no negative values)
- Precision: Up to 2 decimal places
- Maximum: ₹99,999,999.99

---

## 7. RATE LIMITING & PAGINATION

**Pagination Defaults**:
- Default page size: 10
- Max page size: 100
- Default sort: createdDate DESC

**Rate Limiting** (Future Enhancement):
- 100 requests per minute per user
- 1000 requests per hour per user

---

## 8. API DOCUMENTATION (SWAGGER/OPENAPI)

**Swagger UI**: `http://localhost:8080/swagger-ui.html`
**OpenAPI JSON**: `http://localhost:8080/v3/api-docs`
**OpenAPI YAML**: `http://localhost:8080/v3/api-docs.yaml`

---

## 9. SAMPLE API CALL SEQUENCES

### 9.1 Complete Claim Processing Flow

```bash
# 1. Create Claim (Upload Documents)
curl -X POST http://localhost:8080/api/claims \
  -F "claimForm=@claim_form.pdf" \
  -F "combinedDocument=@hospital_docs.pdf"

# Response: { claimId: "CLM-2026-000001", status: "APPROVED" }

# 2. Get Claim Details
curl -X GET http://localhost:8080/api/claims/CLM-2026-000001

# Response: Complete claim with all details

# 3. Get Rule Results
curl -X GET http://localhost:8080/api/claims/CLM-2026-000001/rules

# Response: All 10 rule evaluation results

# 4. Export to PDF
curl -X GET http://localhost:8080/api/claims/CLM-2026-000001/pdf \
  --output claim-CLM-2026-000001.pdf

# 5. Search Dashboard
curl -X GET "http://localhost:8080/api/claims?claimId=CLM-2026&status=APPROVED&page=1&size=10"

# Response: List of matching claims
```

---

## 10. AUTHENTICATION & AUTHORIZATION (FUTURE)

**Authentication Method**: JWT (Phase 2)
**Token Endpoint**: `POST /api/auth/login`
**Token Header**: `Authorization: Bearer <jwt_token>`

**Roles**:
- `AGENT`: Can create claims, view claims
- `ADMIN`: Can view all claims, modify policies
- `AUDITOR`: Read-only access to all claims

---

**NEXT STEP**: Create DEVELOPMENT PLAN with detailed implementation phases and milestones.

