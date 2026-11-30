#!/usr/bin/env bash
set -euo pipefail

API_URL="${API_URL:-http://localhost:9966/petclinic}"
FRONT_URL="${FRONT_URL:-http://localhost:${FRONT_PORT:-4200}}"

failures=0

expect() {
  local label="$1" expected="$2" actual="$3"
  if [[ "$actual" == "$expected" ]]; then
    printf 'PASS  %-46s %s\n' "$label" "$actual"
  else
    printf 'FAIL  %-46s expected %s, got %s\n' "$label" "$expected" "$actual"
    failures=$((failures + 1))
  fi
}

status() {
  curl -s -o /dev/null -w '%{http_code}' "$@"
}

expect "API health" 200 "$(status "$API_URL/actuator/health")"
expect "API lists pet types" 200 "$(status "$API_URL/api/pettypes")"
expect "API lists owners" 200 "$(status "$API_URL/api/owners")"
expect "API rejects an invalid owner" 400 "$(status -X POST -H 'Content-Type: application/json' -d '{}' "$API_URL/api/owners")"
expect "Front serves the application" 200 "$(status "$FRONT_URL/")"
expect "Front serves deep links" 200 "$(status "$FRONT_URL/owners")"

seeded_owners="$(curl -s "$API_URL/api/owners" | grep -o '"lastName"' | wc -l | tr -d ' ')"
if ((seeded_owners > 0)); then
  printf 'PASS  %-46s %s\n' "Seed data is loaded" "$seeded_owners owners"
else
  printf 'FAIL  %-46s %s\n' "Seed data is loaded" "no owners"
  failures=$((failures + 1))
fi

if ((failures > 0)); then
  echo "$failures check(s) failed"
  exit 1
fi
echo "All checks passed"
