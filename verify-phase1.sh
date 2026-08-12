#!/bin/bash

# Phase 1 Setup Verification Script
# Run this after environment setup to verify everything is configured correctly

echo "=========================================="
echo "TPA CLAIM PROCESSING - PHASE 1 VERIFICATION"
echo "=========================================="
echo ""

# Color codes
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to check command existence
check_command() {
    if command -v $1 &> /dev/null; then
        echo -e "${GREEN}✓${NC} $1 is installed"
        $1 --version 2>/dev/null || $1 -v 2>/dev/null
    else
        echo -e "${RED}✗${NC} $1 is NOT installed"
        return 1
    fi
}

# Function to check file/directory existence
check_file() {
    if [ -f "$1" ] || [ -d "$1" ]; then
        echo -e "${GREEN}✓${NC} $1 exists"
    else
        echo -e "${RED}✗${NC} $1 NOT FOUND"
        return 1
    fi
}

echo "1. Checking Prerequisites..."
echo "------------------------------------"
check_command "java"
check_command "mvn"
check_command "node"
check_command "npm"
check_command "psql"
check_command "docker"
echo ""

echo "2. Checking Backend Files..."
echo "------------------------------------"
check_file "backend/pom.xml"
check_file "backend/Dockerfile"
check_file "backend/src/main/resources/application.yml"
check_file "backend/src/main/java/com/tpa/claim/TpaClaimProcessingApplication.java"
check_file "backend/database/schema.sql"
echo ""

echo "3. Checking Frontend Files..."
echo "------------------------------------"
check_file "frontend/package.json"
check_file "frontend/vite.config.js"
check_file "frontend/Dockerfile"
check_file "frontend/nginx.conf"
echo ""

echo "4. Checking Docker & Configuration..."
echo "------------------------------------"
check_file "docker-compose.yml"
check_file ".env.example"
check_file ".gitignore"
echo ""

echo "5. Checking Project Structure..."
echo "------------------------------------"
# Count directories
backend_files=$(find backend -type f 2>/dev/null | wc -l)
frontend_files=$(find frontend -type f 2>/dev/null | wc -l)

echo "Backend files: $backend_files"
echo "Frontend files: $frontend_files"
echo ""

echo "6. Optional: Database Verification"
echo "------------------------------------"
echo "To verify database:"
echo "  psql -U postgres -c \"\\l\" | grep tpa_claim"
echo "  psql -U postgres -d tpa_claim -c \"\\dt\""
echo ""

echo "=========================================="
echo "PHASE 1 VERIFICATION COMPLETE"
echo "=========================================="
echo ""
echo "Next steps:"
echo "1. Verify all checks are GREEN (✓)"
echo "2. If any are RED (✗), refer to PHASE-1-COMPLETE.md"
echo "3. Create database: createdb -U postgres tpa_claim"
echo "4. Load schema: psql -U postgres -d tpa_claim -f backend/database/schema.sql"
echo "5. Start backend: cd backend && mvn spring-boot:run"
echo "6. Start frontend: cd frontend && npm run dev"
echo ""
