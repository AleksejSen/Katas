# Learn: Vertical vs Horizontal Scaling

The ideas behind this kata. The task is in [README.md](README.md).

## Concepts

- **Vertical scaling (scale up):** give the server more CPU, RAM or faster disks. Nothing in the architecture changes, so this is the simplest option, and with low traffic it is a great one. The book lists its limits:
  - There is a hard limit, because you cannot add unlimited CPU and RAM to one machine.
  - There is no failover or redundancy. When the one big server goes down, the whole site goes down with it.
  - Big machines cost disproportionately more than several small ones.
- **Horizontal scaling (scale out):** add more servers to the pool. This is how large systems grow, because capacity is almost unlimited and one failed server no longer takes everything down. The price is complexity: something must spread the traffic (a load balancer, A04), and the servers must be **stateless** (A02, A08) so that any of them can answer any request.
- **CPU limits in containers:** `cpus: 0.25` uses the Linux CFS quota: in every 100 ms period the container may use 25 ms of CPU time and is then paused until the next period. That is why latency jumps so much under load: requests wait in line for CPU time.
- **Queueing and latency:** a single request to `/cpu` takes about 50 ms with a full core. With 8 concurrent clients and a quarter of a core, each request waits behind the others, so p50 latency is about 1 s. Throughput (rps) and latency are linked: once a server is saturated, more load does not raise throughput, it only grows the queue and the latency.
- **Why 2 CPUs did not help:** this app is a single Python process. Python's *Global Interpreter Lock* (GIL) lets only one thread run Python code at a time, so the process can never use more than one core, however many you give it. That is a real-world lesson about vertical scaling: **software must be able to use the bigger machine.** Common fixes are more processes per server (gunicorn workers, nginx `worker_processes auto`) or, as in Part 3, more servers. Many databases hit similar limits from locks and single-threaded parts.
- **Throughput adds up horizontally:** three 1-CPU replicas give roughly three times the throughput of one, as long as the shared parts (here the database) are not the bottleneck. For `/cpu` the database is not involved. For `/visits` it is, and adding web servers would eventually just move the bottleneck to Postgres. Chapter 1 handles that with replication (A05), caching (A06) and sharding (A12).
- **Replicas and ports:** a host port can be bound by only one process. With several replicas you either give each one its own port (what you did here) or put one entry point in front of all of them (a load balancer, which is the standard answer).

## Reference numbers

Measured on a 16-core laptop with `-c 8 -d 5`. Your numbers will differ, but the shape should be the same:

| Setup | rps | p50 |
|---|---|---|
| 1 × 0.25 CPU | ~7 | ~1100 ms |
| 1 × 1 CPU | ~46 | ~150 ms |
| 1 × 2 CPU | ~42 (no gain) | ~140 ms |
| 3 × 1 CPU | ~40 each, ~120 total | |

## Questions to answer in NOTES.md

1. Name two situations where vertical scaling is the right choice.
2. Why did 2 CPUs give no gain? What would you change in the app or its deployment to use them?
3. With three replicas, what is still a single point of failure?
4. Why are three clients that each know one port not the same as real horizontal scaling?

## Commands

### `docker stats`

Live resource use per container: CPU % (100 % = one full core), memory, network and block I/O. A container limited to `cpus: 0.25` tops out at about 25 %.

### `docker compose up --scale SERVICE=N` vs `deploy.replicas`

Both run N containers of one service. `--scale` applies only to that command. `deploy: replicas: N` in the file is declarative and stays in effect for every later `docker compose up`.

### Resource limits in Compose

```yaml
services:
  web:
    cpus: 1.0          # short form
    mem_limit: 256m
    # or the long form:
    deploy:
      resources:
        limits: { cpus: "1.0", memory: 256M }
```
