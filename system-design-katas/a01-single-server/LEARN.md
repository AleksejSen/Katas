# Learn: Single Server

The ideas behind this kata. The task is in [README.md](README.md).

## Concepts

- **Single server setup:** web app, database and cache all run on one machine. The request flow is: the user resolves a domain name with DNS, gets the server's IP address, sends HTTP requests to it and gets HTML or JSON back. It is simple, cheap and the right way to start.
- **Single point of failure (SPOF):** a part whose failure takes down the whole system. In a single server setup, *every* part is a SPOF: one bad disk, one crash, one deploy that fails, and the site is gone. The rest of Track A removes SPOFs one by one.
- **Container filesystem is temporary:** a container's writable layer lives exactly as long as the container. `docker compose restart` stops and starts the *same* container, so files survive. `docker compose down` *deletes* the container, so files written inside it are lost. That is what happened to the visit counter in step 7.
- **Volumes:** a named volume is storage managed by Docker that exists independently of containers. Mounting it at `/data` makes the database file outlive any container. In real systems the same idea appears as attached disks (AWS EBS, a SAN) or, better, a separate database server (kata A02).
- **Restart policies:** they tell Docker what to do when the main process exits.

  | Policy | Restarts after a crash | Restarts after Docker/host reboot | After `docker stop` |
  |---|---|---|---|
  | `no` (default) | no | no | stays stopped |
  | `on-failure` | only for exit code ≠ 0 | yes | stays stopped |
  | `always` | yes | yes | starts again on daemon restart |
  | `unless-stopped` | yes | yes, unless you stopped it | stays stopped |

  On a real Linux server, systemd does the same job (`Restart=on-failure` in a unit file).
- **Restarting is not high availability:** the restart takes time, and requests during that time fail. A restart also does not help if the whole machine dies. Real availability needs a *second* server (kata A04).
- **Exit codes:** `0` means a clean exit, `1` means the app reported an error, `137` = 128 + 9 means it was killed with SIGKILL (often by the out-of-memory killer), and `143` = 128 + 15 means SIGTERM.
- **Why `/visits` is slower than `/`:** each visit opens the database, writes a row to disk and counts all rows. Disk I/O and locking cost far more than building a small JSON reply. This is why the database is usually the first bottleneck, and why chapter 1 adds a cache tier later.

## Questions to answer in NOTES.md

1. What is the difference between `restart` and `down` + `up` for the data inside a container?
2. With `restart: on-failure`, does the server come back after `docker compose exec web kill 1`? Why or why not? (Hint: what exit code does the app use on SIGTERM?)
3. What are three ways this single server can fail that a restart policy cannot fix?
4. Your baseline: requests per second and p95 latency for `/` and `/visits`.

## Commands

### `docker compose logs`

Shows what the containers wrote to stdout and stderr. Docker captures it, so apps in containers should log to stdout, not to files.

```bash
docker compose logs web                 # everything so far
docker compose logs -f --tail 20 web    # follow, starting with the last 20 lines
docker compose logs --since 2m web      # only the last two minutes
docker compose logs --no-log-prefix web # without the "web-1 |" prefix, easier for awk
```

### `docker compose ps -a`

Lists the containers of this project, *including stopped ones* (`-a`), with state and exit code, for example `Exited (1) 5 seconds ago`.

### `docker inspect`

The full state of a container as JSON. Use `--format` to pick fields:

```bash
docker inspect $(docker compose ps -q web) --format '{{.State.Status}} exit={{.State.ExitCode}} restarts={{.RestartCount}}'
docker inspect $(docker compose ps -q web) --format '{{json .Mounts}}' | jq
```
