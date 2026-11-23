# Kata A01: Single Server

Every system starts as one server that does everything: it runs the code, stores the data and answers users. This kata looks at what that means in practice and fixes its two most basic problems: data that disappears and a process that stays dead.

**Book:** *System Design Interview*, chapter 1, "Single server setup".
**Theory:** [LEARN.md](LEARN.md)

## Setup

```bash
cd a01-single-server
docker compose up -d --build
```

The app listens on <http://localhost:8080>. All endpoints are listed at the top of [`../common/app/app.py`](../common/app/app.py).

## The task

### Part 1: Look around

1. Call `curl localhost:8080/` a few times. What is `server`? Where does that name come from? (`docker compose ps`, `docker ps`)
2. Call `curl localhost:8080/visits` five times. Every call writes one row to the database.
3. Open a second terminal and follow the logs with `docker compose logs -f web`. Call some endpoints, including `/fail` and `/nope`, and watch the log lines.
4. Find the database file inside the container: `docker compose exec web ls -l /data`.
5. Count the rows yourself, without the app:
   `docker compose exec web python -c "import sqlite3; print(sqlite3.connect('/data/app.db').execute('select count(*) from visits').fetchone())"`

### Part 2: Break it

6. `docker compose restart web`, then call `/visits`. Is the count still there?
7. `docker compose down`, then `docker compose up -d`, then `/visits`. Where did the visits go? Explain the difference between step 6 and step 7.
8. Call `curl localhost:8080/crash`. This simulates a bug that kills the process. Is the site still up? Look at `docker compose ps -a` and the exit code.
9. Write down in a `NOTES.md` file: if this single server dies, which parts of the system are gone? (Spoiler: all of them. This is a *single point of failure*.)

### Part 3: Fix it

10. Make the database survive `docker compose down` / `up`. Use a **named volume** mounted at `/data`.
11. Make the server restart by itself after a crash. Use a **restart policy**.
12. Apply the changes with `docker compose up -d` and repeat steps 7 and 8.

### Part 4: Measure a baseline

13. Run a load test and write the numbers in `NOTES.md`. Later katas compare against them.
    ```bash
    python3 ../common/tools/load.py http://localhost:8080/ -c 4 -d 5
    python3 ../common/tools/load.py http://localhost:8080/visits -c 4 -d 5
    ```
    Why is `/visits` slower than `/`?
14. Use the logs to count how many requests returned each status code:
    ```bash
    docker compose logs web --no-log-prefix | awk '{print $(NF-2)}' | sort | uniq -c
    ```

## Verify

```bash
./verify.sh
```

The script runs `docker compose down` + `up` and calls `/crash` itself, then checks that the data and the server both come back.

## Useful commands

- `docker compose up -d --build` start or apply changes
- `docker compose ps -a` state and exit codes, including stopped containers
- `docker compose logs -f web` follow logs; `--since 5m`, `--tail 20`
- `docker compose exec web sh` shell inside the container
- `docker volume ls`, `docker volume inspect <name>`
- `docker inspect <container> --format '{{.RestartCount}} {{.State.ExitCode}}'`

## Cleanup

```bash
docker compose down        # keeps the named volume
docker compose down -v     # also deletes the data
```

The solution is in [`solution/compose.yaml`](solution/compose.yaml). Try first.
