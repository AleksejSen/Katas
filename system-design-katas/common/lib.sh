# Shared helpers for verify.sh scripts. Source it from a kata directory:
#   . ../common/lib.sh

PASS=0
FAIL=0
BASE=${BASE:-http://localhost:8080}

pass() { printf '  \033[32mPASS\033[0m %s\n' "$1"; PASS=$((PASS + 1)); }
fail() {
  printf '  \033[31mFAIL\033[0m %s\n' "$1"
  [ -n "${2:-}" ] && printf '       hint: %s\n' "$2"
  FAIL=$((FAIL + 1))
}
section() { printf '\n\033[1m%s\033[0m\n' "$1"; }

# check "description" "hint" command args...   -> PASS if the command succeeds
check() {
  local desc=$1 hint=$2
  shift 2
  if "$@" >/dev/null 2>&1; then pass "$desc"; else fail "$desc" "$hint"; fi
}

need() {
  for c in "$@"; do
    command -v "$c" >/dev/null || { echo "missing command: $c"; exit 2; }
  done
}

summary() {
  echo
  if [ "$FAIL" -eq 0 ]; then
    printf '\033[32mAll %d checks passed. Kata complete.\033[0m\n' "$PASS"
  else
    printf '\033[31m%d of %d checks failed.\033[0m\n' "$FAIL" $((PASS + FAIL))
    exit 1
  fi
}

# http_code URL [timeout]   -> prints the status code, 000 if no answer
http_code() { curl -s -o /dev/null -w '%{http_code}' --max-time "${2:-5}" "$1"; }

# wait_http URL [seconds]   -> waits until URL answers 200
wait_http() {
  local i
  for i in $(seq "${2:-30}"); do
    [ "$(http_code "$1" 2)" = 200 ] && return 0
    sleep 1
  done
  return 1
}

# servers_seen URL N        -> number of distinct "server" values in N responses
servers_seen() {
  local i
  for i in $(seq "$2"); do curl -s --max-time 5 "$1" | jq -r '.server // empty' 2>/dev/null; done |
    sort -u | grep -c .
}

# failures URL N [timeout]  -> number of non-200 answers in N requests
failures() {
  local i n=0
  for i in $(seq "$2"); do
    [ "$(http_code "$1" "${3:-5}")" = 200 ] || n=$((n + 1))
  done
  echo "$n"
}

# container_of SERVICE      -> container id of the first replica
container_of() { docker compose ps -q "$1" 2>/dev/null | head -1; }

# compose_up                -> apply compose.yaml changes, build the app if needed
compose_up() {
  echo "Applying compose.yaml (docker compose up -d --build) ..."
  docker compose up -d --build --remove-orphans >/tmp/kata-compose-up.log 2>&1 || {
    fail "docker compose up failed" "see /tmp/kata-compose-up.log"
    summary
  }
}
