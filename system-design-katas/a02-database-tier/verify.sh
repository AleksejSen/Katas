#!/usr/bin/env bash
# Kata A02 checks. Run from anywhere: ./verify.sh
cd "$(dirname "$0")" || exit 2
. ../common/lib.sh
need docker curl jq

compose_up
wait_http "$BASE/health" || { fail "web answers on $BASE/health" "docker compose logs web"; summary; }

section "Separate database tier"
db=$(container_of db)
check "a db service is running" "add a service called db" test -n "$db"
[ -n "$db" ] || summary
check "db uses a postgres image" "image: postgres:17-alpine" \
  sh -c "docker inspect $db --format '{{.Config.Image}}' | grep -q postgres"

wait_http "$BASE/visits" 30
check "/visits is stored in Postgres" \
  "set DATABASE_URL to postgresql://USER:PASSWORD@db:5432/DBNAME (see docker compose logs web)" \
  sh -c "curl -s $BASE/visits | jq -e '.db == \"postgres\" and .visits >= 1'"

section "The database is only reachable from the app"
check "db publishes no ports to the host" "remove 'ports:' from db; the app reaches it over the Docker network" \
  test -z "$(docker inspect "$db" --format '{{range $p, $b := .NetworkSettings.Ports}}{{if $b}}{{$p}}{{end}}{{end}}')"
nets_db=$(docker inspect "$db" --format '{{range $n, $_ := .NetworkSettings.Networks}}{{$n}} {{end}}' | wc -w)
nets_web=$(docker inspect "$(container_of web)" --format '{{range $n, $_ := .NetworkSettings.Networks}}{{$n}} {{end}}' | wc -w)
check "db is on exactly one network, web is on two (frontend + backend)" \
  "define networks frontend and backend; put web on both and db only on backend" \
  test "$nets_db" -eq 1 -a "$nets_web" -eq 2
check "db has a healthcheck that reports healthy" "healthcheck with pg_isready" \
  sh -c "docker inspect $db --format '{{.State.Health.Status}}' 2>/dev/null | grep -qx healthy"

section "Data lives in the database tier"
before=$(curl -s "$BASE/visits" | jq -r '.visits // 0')
docker compose rm -sf web >/dev/null 2>&1          # throw away the web server completely
docker compose up -d >/dev/null 2>&1
wait_http "$BASE/health"
after=$(curl -s "$BASE/visits" | jq -r '.visits // 0')
check "a brand-new web container sees the old visits ($before -> $after)" \
  "the web container must not keep data; it all lives in db" test "$after" -gt "$before"
rows=$(docker compose exec -T db sh -c 'psql -U "$POSTGRES_USER" -d "${POSTGRES_DB:-$POSTGRES_USER}" -tAc "select count(*) from visits"' 2>/dev/null | tr -d '[:space:]')
check "psql in the db container counts the same rows ($rows)" "docker compose exec db psql -U app -d app" \
  test "${rows:-0}" -ge "$after"

docker compose down >/dev/null 2>&1
docker compose up -d >/dev/null 2>&1
wait_http "$BASE/visits" 30
again=$(curl -s "$BASE/visits" | jq -r '.visits // 0')
check "visits survive docker compose down + up ($after -> $again)" "give db a named volume at /var/lib/postgresql/data" \
  test "$again" -gt "$after"

summary
