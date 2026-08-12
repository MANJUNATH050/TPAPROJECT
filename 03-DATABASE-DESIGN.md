# TPA INSURANCE CLAIM PROCESSING SYSTEM
## DATABASE DESIGN & SCHEMA

---

## 1. DATABASE OVERVIEW

**Database System**: PostgreSQL 13+
**Schema Name**: tpa_claim
**Character Set**: UTF-8
**Collation**: en_US.UTF-8

---

## 2. ENTITY DEFINITIONS & RELATIONSHIPS

### 2.1 POLICY Table

Stores insurance policy master data for validation.

```sql
CREATE TABLE policy (
    id BIGSERIAL PRIMARY KEY,
    policy_number VARCHAR(50) NOT NULL UNIQUE,
    policy_id VARCHAR(50),
    policy_name VARCHAR(255) NOT NULL,
    carrier_name VARCHAR(255) NOT NULL,
    customer_name VARCHAR(255) NOT NULL,
    policy_start_date DATE NOT NULL,
    policy_end_date DATE NOT NULL,
    status VARCHAR(20) NOT NULL CHECK (status IN ('ACTIVE', 'INACTIVE')),
    created_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT chk_date_range CHECK (policy_start_date <= policy_end_date),
    CONSTRAINT chk_policy_number_not_empty CHECK (LENGTH(TRIM(policy_number)) > 0)
);

CREATE INDEX idx_policy_number ON policy(policy_number);
CREATE INDEX idx_policy_status ON policy(status);
CREATE INDEX idx_policy_date_range ON policy(policy_start_date, policy_end_date);
```

**Columns**:
- `id`: Unique policy identifier
- `policy_number`: Insurance policy number (searchable)
- `policy_id`: Alternate policy identifier
- `policy_name`: Human-readable policy name
- `carrier_name`: Insurance carrier/company name
- `customer_name`: Policy holder name
- `policy_start_date`: Policy activation date
- `policy_end_date`: Policy expiration date
- `status`: ACTIVE or INACTIVE
- `created_date`: Audit timestamp
- `updated_date`: Audit timestamp

---

### 2.2 CLAIM Table

Core claim record tracking and orchestration.

```sql
CREATE TABLE claim (
    id BIGSERIAL PRIMARY KEY,
    claim_id VARCHAR(20) NOT NULL UNIQUE,
    policy_id BIGINT NOT NULL,
    created_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    processed_date TIMESTAMP,
    status VARCHAR(30) NOT NULL 
        CHECK (status IN ('APPROVED', 'REJECTED', 'NEEDS_MANUAL_REVIEW', 'PROCESSING', 'PENDING')),
    decision_reason TEXT,
    claim_json JSONB,
    
    CONSTRAINT fk_claim_policy FOREIGN KEY (policy_id) REFERENCES policy(id),
    CONSTRAINT chk_claim_id_format CHECK (claim_id ~ '^CLM-\d{4}-\d{6}$')
);

CREATE UNIQUE INDEX idx_claim_id ON claim(claim_id);
CREATE INDEX idx_claim_status ON claim(status);
CREATE INDEX idx_claim_created_date ON claim(created_date);
CREATE INDEX idx_claim_policy_id ON claim(policy_id);
```

**Columns**:
- `id`: Surrogate key
- `claim_id`: Business key in format CLM-YYYY-XXXXXX
- `policy_id`: Foreign key to policy table
- `created_date`: When claim was initiated
- `processed_date`: When claim processing completed
- `status`: Current claim status
- `decision_reason`: Reason for final decision
- `claim_json`: Complete claim JSON for API response

**Indexes**:
- Unique on `claim_id` for fast lookup
- On `status` for filtering and dashboard
- On `created_date` for report sorting
- On `policy_id` for relationship queries

---

### 2.3 DOCUMENT Table

Tracks uploaded documents and their OCR results.

```sql
CREATE TABLE document (
    id BIGSERIAL PRIMARY KEY,
    claim_id BIGINT NOT NULL,
    document_type VARCHAR(50) NOT NULL 
        CHECK (document_type IN ('CLAIM_FORM', 'COMBINED_HOSPITAL_DOCUMENT')),
    file_name VARCHAR(255) NOT NULL,
    file_type VARCHAR(10) NOT NULL CHECK (file_type IN ('PDF', 'JPG', 'PNG')),
    file_size BIGINT NOT NULL CHECK (file_size > 0 AND file_size <= 26843545),
    storage_path VARCHAR(500) NOT NULL,
    upload_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    processing_status VARCHAR(20) NOT NULL 
        CHECK (processing_status IN ('PENDING', 'PROCESSING', 'COMPLETED', 'FAILED')),
    raw_ocr_text TEXT,
    ocr_error_message TEXT,
    
    CONSTRAINT fk_document_claim FOREIGN KEY (claim_id) REFERENCES claim(id) ON DELETE CASCADE,
    CONSTRAINT chk_file_name_not_empty CHECK (LENGTH(TRIM(file_name)) > 0)
);

CREATE INDEX idx_document_claim_id ON document(claim_id);
CREATE INDEX idx_document_type ON document(claim_id, document_type);
CREATE INDEX idx_document_processing_status ON document(processing_status);
```

**Columns**:
- `claim_id`: Reference to parent claim
- `document_type`: CLAIM_FORM or COMBINED_HOSPITAL_DOCUMENT
- `file_name`: Original uploaded file name
- `file_type`: PDF, JPG, or PNG
- `file_size`: Bytes (max 25MB)
- `storage_path`: Where file is stored (local or cloud path)
- `upload_date`: When document was uploaded
- `processing_status`: PENDING, PROCESSING, COMPLETED, or FAILED
- `raw_ocr_text`: Raw text extracted from document (for audit)
- `ocr_error_message`: If OCR failed, the error details

**Constraints**:
- Exactly two documents per claim (enforced at application layer)
- Only valid document types
- File size between 1 byte and 25MB

---

### 2.4 CLAIM_FORM_DATA Table

Structured extraction from Claim Form document.

```sql
CREATE TABLE claim_form_data (
    id BIGSERIAL PRIMARY KEY,
    claim_id BIGINT NOT NULL UNIQUE,
    policy_number VARCHAR(50),
    policy_id VARCHAR(50),
    customer_name VARCHAR(255),
    carrier_name VARCHAR(255),
    policy_name VARCHAR(255),
    patient_name VARCHAR(255),
    patient_name_normalized VARCHAR(255),
    hospital_name VARCHAR(255),
    hospital_name_normalized VARCHAR(255),
    admission_date DATE,
    discharge_date DATE,
    claimed_amount NUMERIC(15, 2),
    claim_type VARCHAR(20) CHECK (claim_type IN ('CASHLESS', 'REIMBURSEMENT')),
    raw_extracted_data JSONB,
    extraction_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT fk_form_data_claim FOREIGN KEY (claim_id) REFERENCES claim(id) ON DELETE CASCADE
);

CREATE INDEX idx_form_data_patient_name ON claim_form_data(patient_name_normalized);
CREATE INDEX idx_form_data_hospital_name ON claim_form_data(hospital_name_normalized);
CREATE INDEX idx_form_data_admission_date ON claim_form_data(admission_date);
CREATE INDEX idx_form_data_policy_number ON claim_form_data(policy_number);
```

**Columns**:
- All fields extracted from claim form
- Both raw and normalized versions for name/hospital
- `raw_extracted_data`: JSONB of OCR-extracted object
- Date/amount fields support comparisons and validation

---

### 2.5 DISCHARGE_SUMMARY Table

Structured extraction from Discharge Summary (part of Combined PDF).

```sql
CREATE TABLE discharge_summary (
    id BIGSERIAL PRIMARY KEY,
    claim_id BIGINT NOT NULL UNIQUE,
    patient_name VARCHAR(255),
    patient_name_normalized VARCHAR(255),
    hospital_name VARCHAR(255),
    hospital_name_normalized VARCHAR(255),
    admission_date DATE,
    discharge_date DATE,
    diagnosis TEXT,
    raw_extracted_data JSONB,
    extraction_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT fk_discharge_claim FOREIGN KEY (claim_id) REFERENCES claim(id) ON DELETE CASCADE
);

CREATE INDEX idx_discharge_patient_name ON discharge_summary(patient_name_normalized);
CREATE INDEX idx_discharge_hospital_name ON discharge_summary(hospital_name_normalized);
CREATE INDEX idx_discharge_dates ON discharge_summary(admission_date, discharge_date);
```

**Columns**:
- Extracted from Discharge Summary portion of Combined PDF
- Normalized fields for consistent comparison
- Diagnosis as text (possibly multi-line)

---

### 2.6 HOSPITAL_BILL Table

Structured extraction from Final Hospital Bill (part of Combined PDF).

```sql
CREATE TABLE hospital_bill (
    id BIGSERIAL PRIMARY KEY,
    claim_id BIGINT NOT NULL UNIQUE,
    patient_name VARCHAR(255),
    patient_name_normalized VARCHAR(255),
    hospital_name VARCHAR(255),
    hospital_name_normalized VARCHAR(255),
    bill_number VARCHAR(100),
    bill_date DATE,
    total_bill_amount NUMERIC(15, 2),
    raw_extracted_data JSONB,
    extraction_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT fk_bill_claim FOREIGN KEY (claim_id) REFERENCES claim(id) ON DELETE CASCADE
);

CREATE INDEX idx_bill_patient_name ON hospital_bill(patient_name_normalized);
CREATE INDEX idx_bill_hospital_name ON hospital_bill(hospital_name_normalized);
CREATE INDEX idx_bill_amount ON hospital_bill(total_bill_amount);
```

**Columns**:
- Extracted from Hospital Bill portion of Combined PDF
- Bill number may be important for verification
- Total bill amount used in RULE-08 comparison
- Normalized fields for matching

---

### 2.7 CLAIM_DECISION Table

Final decision and decision metadata.

```sql
CREATE TABLE claim_decision (
    id BIGSERIAL PRIMARY KEY,
    claim_id BIGINT NOT NULL UNIQUE,
    final_status VARCHAR(30) NOT NULL 
        CHECK (final_status IN ('APPROVED', 'REJECTED', 'NEEDS_MANUAL_REVIEW')),
    triggered_rule_ids TEXT,
    decision_reason TEXT,
    decision_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT fk_decision_claim FOREIGN KEY (claim_id) REFERENCES claim(id) ON DELETE CASCADE
);

CREATE INDEX idx_decision_status ON claim_decision(final_status);
CREATE INDEX idx_decision_date ON claim_decision(decision_date);
```

**Columns**:
- `triggered_rule_ids`: Comma-separated list of rule IDs that triggered
- `decision_reason`: Summary of why decision was made
- `decision_date`: When decision was generated

---

### 2.8 RULE_RESULT Table

Complete evaluation result for every rule (all 10 rules stored for every claim).

```sql
CREATE TABLE rule_result (
    id BIGSERIAL PRIMARY KEY,
    claim_id BIGINT NOT NULL,
    rule_id VARCHAR(20) NOT NULL,
    rule_name VARCHAR(255) NOT NULL,
    passed BOOLEAN NOT NULL,
    triggered BOOLEAN NOT NULL,
    outcome VARCHAR(30) NOT NULL 
        CHECK (outcome IN ('APPROVED', 'REJECTED', 'NEEDS_MANUAL_REVIEW')),
    reason TEXT,
    evaluated_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT fk_rule_result_claim FOREIGN KEY (claim_id) REFERENCES claim(id) ON DELETE CASCADE,
    CONSTRAINT chk_rule_id CHECK (rule_id IN (
        'RULE-01', 'RULE-02', 'RULE-03', 'RULE-04', 'RULE-05',
        'RULE-06', 'RULE-07', 'RULE-08', 'RULE-09', 'RULE-10'
    )),
    CONSTRAINT unique_rule_per_claim UNIQUE (claim_id, rule_id)
);

CREATE INDEX idx_rule_result_claim_id ON rule_result(claim_id);
CREATE INDEX idx_rule_result_rule_id ON rule_result(rule_id);
CREATE INDEX idx_rule_result_outcome ON rule_result(outcome);
```

**Columns**:
- `claim_id`: Reference to claim
- `rule_id`: Identifier (RULE-01 through RULE-10)
- `passed`: Whether rule validation passed
- `triggered`: Whether rule condition was violated
- `outcome`: What decision this rule drives
- `reason`: Detailed explanation

**Uniqueness**:
- One and only one result per rule per claim
- Supports complete audit trail of all rule evaluations

---

## 3. COMPLETE DATABASE SCHEMA SQL

```sql
-- Enable UUID extension if needed
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================================
-- POLICY TABLE
-- ============================================================
CREATE TABLE policy (
    id BIGSERIAL PRIMARY KEY,
    policy_number VARCHAR(50) NOT NULL UNIQUE,
    policy_id VARCHAR(50),
    policy_name VARCHAR(255) NOT NULL,
    carrier_name VARCHAR(255) NOT NULL,
    customer_name VARCHAR(255) NOT NULL,
    policy_start_date DATE NOT NULL,
    policy_end_date DATE NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE' CHECK (status IN ('ACTIVE', 'INACTIVE')),
    created_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT chk_date_range CHECK (policy_start_date <= policy_end_date),
    CONSTRAINT chk_policy_number_not_empty CHECK (LENGTH(TRIM(policy_number)) > 0)
);

CREATE INDEX idx_policy_number ON policy(policy_number);
CREATE INDEX idx_policy_status ON policy(status);
CREATE INDEX idx_policy_date_range ON policy(policy_start_date, policy_end_date);

-- ============================================================
-- CLAIM TABLE
-- ============================================================
CREATE TABLE claim (
    id BIGSERIAL PRIMARY KEY,
    claim_id VARCHAR(20) NOT NULL UNIQUE,
    policy_id BIGINT NOT NULL,
    created_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    processed_date TIMESTAMP,
    status VARCHAR(30) NOT NULL DEFAULT 'PENDING'
        CHECK (status IN ('APPROVED', 'REJECTED', 'NEEDS_MANUAL_REVIEW', 'PROCESSING', 'PENDING')),
    decision_reason TEXT,
    claim_json JSONB,
    
    CONSTRAINT fk_claim_policy FOREIGN KEY (policy_id) REFERENCES policy(id),
    CONSTRAINT chk_claim_id_format CHECK (claim_id ~ '^CLM-[0-9]{4}-[0-9]{6}$')
);

CREATE UNIQUE INDEX idx_claim_id ON claim(claim_id);
CREATE INDEX idx_claim_status ON claim(status);
CREATE INDEX idx_claim_created_date ON claim(created_date);
CREATE INDEX idx_claim_policy_id ON claim(policy_id);

-- ============================================================
-- DOCUMENT TABLE
-- ============================================================
CREATE TABLE document (
    id BIGSERIAL PRIMARY KEY,
    claim_id BIGINT NOT NULL,
    document_type VARCHAR(50) NOT NULL 
        CHECK (document_type IN ('CLAIM_FORM', 'COMBINED_HOSPITAL_DOCUMENT')),
    file_name VARCHAR(255) NOT NULL,
    file_type VARCHAR(10) NOT NULL CHECK (file_type IN ('PDF', 'JPG', 'PNG')),
    file_size BIGINT NOT NULL CHECK (file_size > 0 AND file_size <= 26843545),
    storage_path VARCHAR(500) NOT NULL,
    upload_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    processing_status VARCHAR(20) NOT NULL DEFAULT 'PENDING'
        CHECK (processing_status IN ('PENDING', 'PROCESSING', 'COMPLETED', 'FAILED')),
    raw_ocr_text TEXT,
    ocr_error_message TEXT,
    
    CONSTRAINT fk_document_claim FOREIGN KEY (claim_id) REFERENCES claim(id) ON DELETE CASCADE,
    CONSTRAINT chk_file_name_not_empty CHECK (LENGTH(TRIM(file_name)) > 0)
);

CREATE INDEX idx_document_claim_id ON document(claim_id);
CREATE INDEX idx_document_type ON document(claim_id, document_type);
CREATE INDEX idx_document_processing_status ON document(processing_status);

-- ============================================================
-- CLAIM_FORM_DATA TABLE
-- ============================================================
CREATE TABLE claim_form_data (
    id BIGSERIAL PRIMARY KEY,
    claim_id BIGINT NOT NULL UNIQUE,
    policy_number VARCHAR(50),
    policy_id VARCHAR(50),
    customer_name VARCHAR(255),
    carrier_name VARCHAR(255),
    policy_name VARCHAR(255),
    patient_name VARCHAR(255),
    patient_name_normalized VARCHAR(255),
    hospital_name VARCHAR(255),
    hospital_name_normalized VARCHAR(255),
    admission_date DATE,
    discharge_date DATE,
    claimed_amount NUMERIC(15, 2),
    claim_type VARCHAR(20) CHECK (claim_type IN ('CASHLESS', 'REIMBURSEMENT')),
    raw_extracted_data JSONB,
    extraction_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT fk_form_data_claim FOREIGN KEY (claim_id) REFERENCES claim(id) ON DELETE CASCADE
);

CREATE INDEX idx_form_data_patient_name ON claim_form_data(patient_name_normalized);
CREATE INDEX idx_form_data_hospital_name ON claim_form_data(hospital_name_normalized);
CREATE INDEX idx_form_data_admission_date ON claim_form_data(admission_date);
CREATE INDEX idx_form_data_policy_number ON claim_form_data(policy_number);

-- ============================================================
-- DISCHARGE_SUMMARY TABLE
-- ============================================================
CREATE TABLE discharge_summary (
    id BIGSERIAL PRIMARY KEY,
    claim_id BIGINT NOT NULL UNIQUE,
    patient_name VARCHAR(255),
    patient_name_normalized VARCHAR(255),
    hospital_name VARCHAR(255),
    hospital_name_normalized VARCHAR(255),
    admission_date DATE,
    discharge_date DATE,
    diagnosis TEXT,
    raw_extracted_data JSONB,
    extraction_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT fk_discharge_claim FOREIGN KEY (claim_id) REFERENCES claim(id) ON DELETE CASCADE
);

CREATE INDEX idx_discharge_patient_name ON discharge_summary(patient_name_normalized);
CREATE INDEX idx_discharge_hospital_name ON discharge_summary(hospital_name_normalized);
CREATE INDEX idx_discharge_dates ON discharge_summary(admission_date, discharge_date);

-- ============================================================
-- HOSPITAL_BILL TABLE
-- ============================================================
CREATE TABLE hospital_bill (
    id BIGSERIAL PRIMARY KEY,
    claim_id BIGINT NOT NULL UNIQUE,
    patient_name VARCHAR(255),
    patient_name_normalized VARCHAR(255),
    hospital_name VARCHAR(255),
    hospital_name_normalized VARCHAR(255),
    bill_number VARCHAR(100),
    bill_date DATE,
    total_bill_amount NUMERIC(15, 2),
    raw_extracted_data JSONB,
    extraction_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT fk_bill_claim FOREIGN KEY (claim_id) REFERENCES claim(id) ON DELETE CASCADE
);

CREATE INDEX idx_bill_patient_name ON hospital_bill(patient_name_normalized);
CREATE INDEX idx_bill_hospital_name ON hospital_bill(hospital_name_normalized);
CREATE INDEX idx_bill_amount ON hospital_bill(total_bill_amount);

-- ============================================================
-- CLAIM_DECISION TABLE
-- ============================================================
CREATE TABLE claim_decision (
    id BIGSERIAL PRIMARY KEY,
    claim_id BIGINT NOT NULL UNIQUE,
    final_status VARCHAR(30) NOT NULL 
        CHECK (final_status IN ('APPROVED', 'REJECTED', 'NEEDS_MANUAL_REVIEW')),
    triggered_rule_ids TEXT,
    decision_reason TEXT,
    decision_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT fk_decision_claim FOREIGN KEY (claim_id) REFERENCES claim(id) ON DELETE CASCADE
);

CREATE INDEX idx_decision_status ON claim_decision(final_status);
CREATE INDEX idx_decision_date ON claim_decision(decision_date);

-- ============================================================
-- RULE_RESULT TABLE
-- ============================================================
CREATE TABLE rule_result (
    id BIGSERIAL PRIMARY KEY,
    claim_id BIGINT NOT NULL,
    rule_id VARCHAR(20) NOT NULL,
    rule_name VARCHAR(255) NOT NULL,
    passed BOOLEAN NOT NULL,
    triggered BOOLEAN NOT NULL,
    outcome VARCHAR(30) NOT NULL 
        CHECK (outcome IN ('APPROVED', 'REJECTED', 'NEEDS_MANUAL_REVIEW')),
    reason TEXT,
    evaluated_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT fk_rule_result_claim FOREIGN KEY (claim_id) REFERENCES claim(id) ON DELETE CASCADE,
    CONSTRAINT chk_rule_id CHECK (rule_id IN (
        'RULE-01', 'RULE-02', 'RULE-03', 'RULE-04', 'RULE-05',
        'RULE-06', 'RULE-07', 'RULE-08', 'RULE-09', 'RULE-10'
    )),
    CONSTRAINT unique_rule_per_claim UNIQUE (claim_id, rule_id)
);

CREATE INDEX idx_rule_result_claim_id ON rule_result(claim_id);
CREATE INDEX idx_rule_result_rule_id ON rule_result(rule_id);
CREATE INDEX idx_rule_result_outcome ON rule_result(outcome);

-- ============================================================
-- AUDIT & SAMPLE DATA
-- ============================================================
```

---

## 4. SAMPLE DATA INSERTION

```sql
-- Sample Policy Data
INSERT INTO policy (policy_number, policy_id, policy_name, carrier_name, customer_name, 
                    policy_start_date, policy_end_date, status)
VALUES
    ('POL-2024-001', 'PID-001', 'Premium Health Plus', 'MediCare Insurance', 
     'John Doe', '2024-01-01'::DATE, '2026-12-31'::DATE, 'ACTIVE'),
    ('POL-2024-002', 'PID-002', 'Family Care Coverage', 'HealthFirst Corp', 
     'Jane Smith', '2023-01-01'::DATE, '2024-12-31'::DATE, 'INACTIVE'),
    ('POL-2024-003', 'PID-003', 'Executive Plus', 'Elite Health Insurance', 
     'Robert Wilson', '2025-01-01'::DATE, '2027-12-31'::DATE, 'ACTIVE');

-- Sample Claim Data (will be generated during application usage)
-- Sample claims will be created when users submit claims through the UI
```

---

## 5. DATABASE PERFORMANCE CONSIDERATIONS

### 5.1 INDEXING STRATEGY

**Composite Indexes for Duplicate Detection**:
```sql
CREATE INDEX idx_duplicate_detection ON claim(
    status,
    created_date
) WHERE status != 'REJECTED';

-- For future duplicate detection queries, index on:
-- policy_number, patient_name_normalized, hospital_name_normalized, admission_date
```

**Full-Text Search (Optional Future Enhancement)**:
```sql
ALTER TABLE claim ADD COLUMN search_vector tsvector;

CREATE INDEX idx_claim_search ON claim USING gin(search_vector);

CREATE TRIGGER trig_claim_search_update BEFORE INSERT OR UPDATE ON claim
FOR EACH ROW EXECUTE FUNCTION tsvector_update_trigger(search_vector, 'pg_catalog.english', claim_id, decision_reason);
```

### 5.2 QUERY OPTIMIZATION

**Pagination Example**:
```sql
SELECT c.claim_id, c.status, c.created_date, c.decision_reason, p.policy_number, p.customer_name
FROM claim c
JOIN policy p ON c.policy_id = p.id
WHERE c.status = 'APPROVED'
ORDER BY c.created_date DESC
LIMIT 10 OFFSET 0;
```

**Duplicate Detection Query**:
```sql
SELECT c.claim_id, cfd.patient_name_normalized, cfd.hospital_name_normalized, cfd.admission_date
FROM claim c
JOIN claim_form_data cfd ON c.id = cfd.claim_id
WHERE c.status != 'REJECTED'
  AND cfd.admission_date = '2026-08-01'::DATE
  AND EXISTS (
      SELECT 1 FROM claim_form_data cfd2
      WHERE cfd2.patient_name_normalized = cfd.patient_name_normalized
        AND cfd2.hospital_name_normalized = cfd.hospital_name_normalized
        AND cfd2.admission_date = cfd.admission_date
      GROUP BY cfd2.claim_id
  );
```

---

## 6. BACKUP & RECOVERY STRATEGY

**Daily Backup**:
```bash
# PostgreSQL backup command
pg_dump -U postgres -h localhost tpa_claim > backup_$(date +%Y%m%d_%H%M%S).sql

# Restore
psql -U postgres -h localhost tpa_claim < backup_20260811_120000.sql
```

**Point-in-Time Recovery**: Enable WAL archiving
```sql
ALTER SYSTEM SET wal_level = replica;
ALTER SYSTEM SET archive_mode = on;
ALTER SYSTEM SET archive_command = 'cp %p /var/lib/postgresql/wal_archive/%f';
```

---

## 7. DATA RETENTION & ARCHIVAL

**Retention Policy**:
- Keep active claims indefinitely
- Archive rejected/approved claims after 7 years for compliance
- Store archive in separate table with timestamp

**Archive Table**:
```sql
CREATE TABLE claim_archive AS (
    SELECT * FROM claim WHERE status IN ('APPROVED', 'REJECTED')
        AND processed_date < CURRENT_TIMESTAMP - INTERVAL '7 years'
);
```

---

## 8. JSONB STORAGE STRUCTURE

**Complete Claim JSON** (stored in `claim.claim_json`):

```json
{
  "claimId": "CLM-2026-000001",
  "claimForm": {
    "policyNumber": "POL-2024-001",
    "policyId": "PID-001",
    "customerName": "John Doe",
    "carrierName": "MediCare Insurance",
    "policyName": "Premium Health Plus",
    "patientName": "John Doe",
    "hospitalName": "Apollo Hospitals",
    "admissionDate": "2026-08-01",
    "dischargeDate": "2026-08-10",
    "claimedAmount": 45000,
    "claimType": "REIMBURSEMENT"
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
  "decision": {
    "status": "NEEDS_MANUAL_REVIEW",
    "triggeredRuleIds": ["RULE-09"],
    "reason": "Claim amount (₹45,000) exceeds high-value threshold (₹50,000) - requires manual underwriter review."
  },
  "ruleResults": [
    {
      "ruleId": "RULE-01",
      "ruleName": "Claim Form Missing",
      "passed": true,
      "triggered": false,
      "reason": "Claim form document present"
    },
    {
      "ruleId": "RULE-09",
      "ruleName": "High Claim Amount",
      "passed": false,
      "triggered": true,
      "reason": "Claimed amount ₹45,000 exceeds configured threshold ₹50,000"
    }
  ]
}
```

---

## 9. AUDIT & COMPLIANCE

**Audit Trail Columns** (added to all tables):
- `created_date`: When record was created
- `updated_date`: When record was last modified (future enhancement)
- `created_by`: User who created (future enhancement)

**Audit Queries**:
```sql
-- All changes to a specific claim
SELECT * FROM rule_result 
WHERE claim_id = 1 
ORDER BY evaluated_date DESC;

-- All documents uploaded for a claim
SELECT * FROM document 
WHERE claim_id = 1 
ORDER BY upload_date DESC;

-- Complete decision audit trail
SELECT c.claim_id, c.status, cd.final_status, cd.decision_date, cd.triggered_rule_ids
FROM claim c
JOIN claim_decision cd ON c.id = cd.claim_id
ORDER BY cd.decision_date DESC;
```

---

## 10. DATA PRIVACY & SECURITY

**Sensitive Data Handling**:
- Policy numbers stored in PLAIN TEXT (for search)
- Patient names stored in PLAIN TEXT (for extraction/verification)
- Consider encryption for future healthcare compliance (HIPAA)
- No credit card or bank details stored

**Future HIPAA Compliance** (Phase 2):
```sql
-- Enable encryption for sensitive fields
ALTER TABLE claim_form_data 
ADD COLUMN patient_name_encrypted BYTEA,
ADD COLUMN hospital_name_encrypted BYTEA;

-- Encrypted data accessed only via application layer with key management
```

---

**NEXT STEP**: Create API DESIGN & SPECIFICATION document with request/response examples and error handling.

