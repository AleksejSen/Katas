# Kata A03: Vertical vs Horizontal Scaling

Traffic grows and the server is too slow. There are two ways to get more capacity: a **bigger server** (vertical scaling, "scale up") or **more servers** (horizontal scaling, "scale out"). In this kata you try both, measure them, and find the limits of each.

**Book:** *System Design Interview*, chapter 1, "Vertical scaling vs horizontal scaling".
**Theory:** [LEARN.md](LEARN.md)

## Setup

```bash
cd a03-vertical-vs-horizontal
docker compose up -d --build
```

`cpus: 0.25` in `compose.yaml` limits the web server to a quarter of one CPU core. That is the size of the "server".

All measurements use the CPU-heavy endpoint `/cpu?work=50000`. Copy this table into `NOTES.md` and fill it in as you go:

| Setup | rps | p50 | p95 |
|---|---|---|---|
| 1 server, 0.25 CPU | | | |
| 1 server, 0.5 CPU | | | |
| 1 server, 1 CPU | | | |
| 1 server, 2 CPU | | | |
| 3 servers, 1 CPU each | | | |

## The task

### Part 1: Measure the small server

1. In a second terminal run `docker stats` and leave it open.
2. Run the load test:
   ```bash
   python3 ../common/tools/load.py "http://localhost:8080/cpu?work=50000" -c 8 -d 10
   ```
   Watch `CPU %` in `docker stats`. Why does it stop at about 25 %? Why is p50 latency so much higher than the time one request takes alone (`curl "localhost:8080/cpu?work=50000"`)?

### Part 2: Scale up (vertical)

3. Change `cpus` to `0.5`, run `docker compose up -d`, and measure again. Then try `1.0` and `2.0`.
4. Look at the 2-CPU result. Did doubling the CPUs double the throughput? What does `docker stats` show? Read "Why 2 CPUs did not help" in [LEARN.md](LEARN.md) once you have a theory.
5. Set `cpus` to `1.0` and keep it.

### Part 3: Scale out (horizontal)

6. Try to start three servers: `docker compose up -d --scale web=3`. Read the error. Why can't three containers all publish port 8080?
7. Change the port mapping so that each replica gets its own host port from the range 8080–8082. (Hint: `"8080-8082:8000"`.)
8. `--scale` on the command line is forgotten on the next `docker compose up`. Put the number of replicas in the file instead: `deploy: replicas: 3`.
9. `docker compose up -d`, then check that `curl localhost:8080/`, `:8081/` and `:8082/` each show a different `server`.
10. Load-test all three at the same time (three terminals, or `&` in one) and add up the rps:
    ```bash
    for p in 8080 8081 8082; do python3 ../common/tools/load.py "http://localhost:$p/cpu?work=50000" -c 8 -d 10 & done; wait
    ```
11. Call `/visits` on each port. All three count in the same database. Why does that work without any changes to the app? (Think back to A02.)

### Part 4: Think about it

12. Horizontal scaling gave you more capacity, but now there are three addresses. Answer in `NOTES.md`: how would a user's browser know which one to use? What happens to the users of `:8081` if that replica dies? That problem is solved in A04.

## Verify

```bash
./verify.sh
```

## Useful commands

- `docker stats` live CPU and memory per container (`--no-stream` for one sample)
- `docker compose ps` replicas show up as `web-1`, `web-2`, `web-3`
- `docker compose port --index 2 web 8000` which host port replica 2 got
- `docker inspect <container> --format '{{.HostConfig.NanoCpus}}'` the CPU limit (1e9 = 1 CPU)
- `nproc` how many cores your own machine has

## Cleanup

```bash
docker compose down -v
```

The solution is in [`solution/compose.yaml`](solution/compose.yaml).
