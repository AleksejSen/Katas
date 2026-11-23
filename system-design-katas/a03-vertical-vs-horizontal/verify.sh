#!/usr/bin/env bash
# Kata A03 checks. Run from anywhere: ./verify.sh
cd "$(dirname "$0")" || exit 2
. ../common/lib.sh
need docker curl jq

compose_up
wait_http "$BASE/health" || { fail "web answers on $BASE/health" "docker compose logs web"; summary; }

section "Vertical: a bigger server"
cpus=$(docker inspect "$(container_of web)" --format '{{.HostConfig.NanoCpus}}')
check "web has at least 1 CPU (cpus: $(awk "BEGIN{print ${cpus:-0}/1e9}"))" "raise 'cpus' on web" \
  test "${cpus:-0}" -ge 1000000000

section "Horizontal: more servers"
n=$(docker compose ps -q web | wc -l)
check "3 web replicas are running ($n)" "deploy: replicas: 3 (in the file, not only --scale, so it survives 'up')" \
  test "$n" -eq 3
for port in 8080 8081 8082; do wait_http "http://localhost:$port/health" 10; done
distinct=$(for port in 8080 8081 8082; do curl -s --max-time 3 "http://localhost:$port/" | jq -r '.server // empty'; done | sort -u | grep -c .)
check "ports 8080, 8081 and 8082 each reach a different replica ($distinct distinct)" \
  "a fixed host port can only be bound once; publish a port range instead" test "$distinct" -eq 3
check "all replicas share one database" "every replica needs the same DATABASE_URL" \
  sh -c 'for p in 8080 8081 8082; do curl -s localhost:$p/visits | jq -e ".db == \"postgres\"" >/dev/null || exit 1; done'

summary
