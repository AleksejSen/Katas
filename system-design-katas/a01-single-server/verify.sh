#!/usr/bin/env bash
# Kata A01 checks. Run from anywhere: ./verify.sh
cd "$(dirname "$0")" || exit 2
. ../common/lib.sh
need docker curl jq

compose_up
wait_http "$BASE/health" || { fail "web answers on $BASE/health" "docker compose logs web"; summary; }

section "The server works"
check "GET / answers 200" "docker compose logs web" test "$(http_code "$BASE/")" = 200
check "GET /visits uses the database" "is DATABASE_URL still set?" \
  sh -c "curl -s $BASE/visits | jq -e '.visits >= 1'"

section "Data survives a redeploy"
before=$(curl -s "$BASE/visits" | jq -r .visits)
echo "  visits before: $before   (running docker compose down + up ...)"
docker compose down >/dev/null 2>&1
docker compose up -d >/dev/null 2>&1
wait_http "$BASE/health"
after=$(curl -s "$BASE/visits" | jq -r .visits)
echo "  visits after:  $after"
check "the visit count continues after down + up" \
  "where does the container keep /data? A container's own filesystem is deleted with it" \
  test "${after:-0}" -gt "${before:-0}"

section "The server comes back after a crash"
curl -s --max-time 2 "$BASE/crash" >/dev/null
echo "  /crash called, waiting up to 15 s for the process to come back ..."
check "web is running again after a crash" \
  "look at the 'restart' key in the compose file reference" wait_http "$BASE/health" 15

summary
