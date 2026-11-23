#!/usr/bin/env bash
# Kata A04 checks. Run from anywhere: ./verify.sh
cd "$(dirname "$0")" || exit 2
. ../common/lib.sh
need docker curl jq

compose_up
section "nginx config"
if docker compose exec -T proxy nginx -t >/tmp/kata-nginx-t.log 2>&1; then
  pass "nginx -t accepts nginx.conf"
  docker compose exec -T proxy nginx -s reload >/dev/null 2>&1
  sleep 2
else
  fail "nginx -t accepts nginx.conf" "$(grep -m1 emerg /tmp/kata-nginx-t.log)"
  summary
fi
wait_http "$BASE/health" || { fail "the proxy answers on $BASE" "docker compose logs proxy"; summary; }

section "Load balancing"
n=$(servers_seen "$BASE/" 12)
check "12 requests reach all 3 app servers ($n seen)" "an upstream block with app1, app2 and app3 (always app1 anyway? read about zone in LEARN.md)" test "$n" -eq 3
published=""
for s in app1 app2 app3; do
  case "$(docker compose port "$s" 8000 2>/dev/null)" in ""|:0) ;; *) published="$published $s" ;; esac
done
check "the app servers are only reachable through the proxy" \
  "remove 'ports:' from:$published" test -z "$published"
check "the app sees the client address in X-Forwarded-For" "proxy_set_header X-Forwarded-For ..." \
  sh -c "curl -s $BASE/ | jq -e '.forwarded_for != null'"
curl -s "$BASE/" >/dev/null
sleep 1
check "the access log shows which upstream answered" \
  "a log_format with \$upstream_addr, used by access_log in the server block" \
  sh -c "docker compose logs --since 5s proxy | grep -Eq '[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+:8000'"

if [ "$n" -ne 3 ]; then
  fail "failover checks skipped" "first make all 3 servers take traffic, otherwise stopping app2 proves nothing"
  summary
fi

section "Failover: a server dies (docker compose stop app2)"
docker compose stop app2 >/dev/null 2>&1
f=$(failures "$BASE/" 12 3)
check "0 of 12 requests fail, none takes over 3 s ($f failed)" \
  "proxy_connect_timeout and proxy_next_upstream; max_fails/fail_timeout to skip the dead server" test "$f" -eq 0
docker compose start app2 >/dev/null 2>&1

section "Failover: a server hangs (docker compose pause app2)"
docker compose exec -T proxy nginx -s reload >/dev/null 2>&1   # app2 may have a new IP after start
sleep 2
since=$(date +%s)
docker compose pause app2 >/dev/null 2>&1
f=$(failures "$BASE/" 9 5)
docker compose unpause app2 >/dev/null 2>&1
check "0 of 9 requests fail, none takes over 5 s ($f failed)" \
  "a hung server accepts the connection but never answers: proxy_read_timeout (default 60 s!)" test "$f" -eq 0
check "the access log shows a request that was retried on another server" \
  "\$upstream_addr lists every server tried, comma-separated" \
  sh -c "docker compose logs --since $since proxy | grep -Eq ':8000, [0-9.]+:8000'"

docker compose exec -T proxy nginx -s reload >/dev/null 2>&1
summary
