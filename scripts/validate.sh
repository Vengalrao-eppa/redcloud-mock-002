#!/usr/bin/env bash
set -e

GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m'

BASE_HTTPS="https://localhost"
BASE_HTTP="http://localhost"
FAILED=0

echo "=================================================="
echo "   RedCloud Microservice v0 Validation Script     "
echo "=================================================="

check_status() {
  local description=$1
  local expected=$2
  local url=$3
  local insecure=${4:-false}

  echo -n "$description... "

  if [ "$insecure" = true ]; then
    RESPONSE=$(curl -s -k -o /dev/null -w "%{http_code}" "$url")
  else
    RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" "$url")
  fi

  if [ "$RESPONSE" -eq "$expected" ]; then
    echo -e "${GREEN}PASS ($RESPONSE)${NC}"
  else
    echo -e "${RED}FAIL ($RESPONSE expected $expected)${NC}"
    FAILED=1
  fi
}

check_status "Testing HTTPS Core API (/api/v1)" 200 "$BASE_HTTPS/api/v1" true
check_status "Testing HTTPS Healthcheck (/healthcheck)" 200 "$BASE_HTTPS/healthcheck" true
check_status "Testing Invalid Path Exception (/unauthorized)" 404 "$BASE_HTTPS/unauthorized" true

echo -n "Testing Plain HTTP Block/Redirect... "
HTTP_RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" "$BASE_HTTP/api/v1")

if [ "$HTTP_RESPONSE" -eq 301 ] || [ "$HTTP_RESPONSE" -eq 308 ] || [ "$HTTP_RESPONSE" -eq 403 ]; then
  echo -e "${GREEN}PASS ($HTTP_RESPONSE)${NC}"
else
  echo -e "${RED}FAIL ($HTTP_RESPONSE)${NC}"
  FAILED=1
fi

echo "=================================================="

if [ "$FAILED" -eq 0 ]; then
  echo "Validation completed successfully."
else
  echo "Validation failed."
  exit 1
fi
