# Kata A02: Database Tier

In A01 the database was a file next to the code, so the web server and the data could only live and die together. The first step to growing is to split them: web/app servers handle traffic, and a separate database server holds the data. After that each tier can be scaled, secured and restarted on its own.

**Book:** *System Design Interview*, chapter 1, "Database" and "Which databases to use?".
**Theory:** [LEARN.md](LEARN.md)

## Setup

```bash
cd a02-database-tier
docker compose up -d --build
curl localhost:8080/visits        # "db": "sqlite"
```

## The task

### Part 1: Add the database server

1. Add a service `db` with the image `postgres:17-alpine`. The image is configured with environment variables: `POSTGRES_USER`, `POSTGRES_PASSWORD`, `POSTGRES_DB`.
2. Give `db` a named volume at `/var/lib/postgresql/data`, so the data survives `docker compose down`.
3. Point the app at it: set `DATABASE_URL` on `web` to `postgresql://USER:PASSWORD@db:5432/DBNAME`. How can the app find a host called `db`?
4. Remove the old `appdata` volume from `web`. The web server should now be *stateless*: no data that matters is stored in it.
5. `docker compose up -d`, then `curl localhost:8080/visits` should show `"db": "postgres"`.

### Part 2: Start in the right order

6. Run `docker compose down && docker compose up -d` and call `/visits` straight away a few times. You may see a `503` while Postgres is still starting. Read the error in the reply.
7. Add a `healthcheck` to `db` with `pg_isready`, and make `web` wait for it with `depends_on` + `condition: service_healthy`. Repeat step 6.

### Part 3: Keep the database private

8. A database should never be reachable from the internet. Make sure `db` has **no** `ports:` entry.
9. Create two networks, `frontend` and `backend`. Put `web` on both and `db` only on `backend`. In a real datacenter this would be two subnets, and the database subnet would have no route to the internet.
10. Prove it: from your host, `nc -zv localhost 5432` must fail. From inside `web` the database must be reachable:
    `docker compose exec web python -c "import socket; socket.create_connection(('db', 5432), 2); print('reachable')"`

### Part 4: Look inside the database

11. Open a SQL shell: `docker compose exec db psql -U app -d app` (use your user and database names).
    - `\dt` lists the tables, and `select * from visits order by id desc limit 5;` shows the latest rows.
    - `select server, count(*) from visits group by server;`
    - `select pid, usename, client_addr, state, query from pg_stat_activity where datname = 'app';` shows who is connected. Where does `client_addr` come from?
12. Turn on connection logging: add `command: ["postgres", "-c", "log_connections=on"]` to `db`. Run `docker compose logs -f db` and call `/visits`. The app opens a **new connection for every request**. Note this, because it becomes a problem under load (connection pooling is a later kata).
13. Kill the tier and watch what happens: `docker compose stop db`, then `curl localhost:8080/visits` and `curl localhost:8080/`. Which endpoint still works? Then `docker compose start db`.

## Verify

```bash
./verify.sh
```

The script deletes the web container and runs `down` + `up` to prove the data lives only in `db`.

## Useful commands

- `docker compose exec db psql -U app -d app -c "select count(*) from visits"`
- `docker compose logs -f db`
- `docker network ls`, `docker network inspect a02-database-tier_backend`
- `docker inspect $(docker compose ps -q db) --format '{{.State.Health.Status}}'`

## Cleanup

```bash
docker compose down -v
```

The solution is in [`solution/compose.yaml`](solution/compose.yaml).
