# System Design Katas

Hands-on system design: build the architectures from *System Design Interview – An Insider's Guide* (Alex Xu) on your own machine, break them, read their logs and fix them. Every kata is a small "datacenter" in Docker Compose with a broken or incomplete starting state, a task, and a `verify.sh` that tests real behaviour (requests, crashes, hangs), not your config files.

Requires Docker with the Compose plugin, `curl`, `jq` and `python3`. Nothing else needs installing; the shared app and the load tester use only the Python standard library.

## How a kata works

```
a04-load-balancer/
  README.md      the task, step by step, with the book section it is based on
  LEARN.md       the theory, commands, and questions to answer in your own NOTES.md
  compose.yaml   the system: services, networks, volumes (you edit it)
  nginx.conf     ... plus any config files the kata is about
  verify.sh      checks the running system; breaks things on purpose (stop, pause, crash)
  solution/      one working answer; try first
```

1. `cd` into the kata and `docker compose up -d --build`.
2. Work through `README.md`. Keep a second terminal with `docker compose logs -f`.
3. Run `./verify.sh` until every check passes.
4. Answer the questions from `LEARN.md` in a `NOTES.md` next to it.
5. `docker compose down -v` before starting the next kata (they all use port 8080).

To compare with the solution: `cp solution/* .` (your version is gone afterwards, so commit or copy it first).

## Shared parts

- [`common/app/`](common/app/): one small HTTP backend used by every kata. Every reply names the server that answered, and it has endpoints to make it slow (`/slow`), CPU-heavy (`/cpu`), failing (`/fail`), crashing (`/crash`) or touching the database (`/visits`). See the top of [`app.py`](common/app/app.py).
- [`common/tools/load.py`](common/tools/load.py): load generator. Prints rps, latency percentiles, status codes and how requests were spread over servers.
  `python3 common/tools/load.py http://localhost:8080/ -c 8 -d 10`
- [`common/lib.sh`](common/lib.sh): helpers for the `verify.sh` scripts.

## Roadmap

✅ built, 🔲 planned. The numbers in brackets are book chapters.

### Track A: Scale from zero to millions of users [1]

The book grows one architecture step by step; each kata starts from the previous one's solution.

| | Kata | You build, break and observe |
|---|---|---|
| ✅ | [A01 Single server](a01-single-server/) | one box does everything; volumes, restart policies, exit codes, baseline load test |
| ✅ | [A02 Database tier](a02-database-tier/) | separate Postgres, readiness/healthchecks, private network, `psql`, `pg_stat_activity` |
| ✅ | [A03 Vertical vs horizontal](a03-vertical-vs-horizontal/) | CPU limits, measuring rps/latency, why 2 CPUs did not help, replicas |
| ✅ | [A04 Load balancer](a04-load-balancer/) | nginx upstreams, forwarded headers, crash vs hang failover, retries, upstream logs |
| 🔲 | A05 Database replication | Postgres primary + read replica, read/write split, replication lag, promote a replica |
| 🔲 | A06 Cache tier | Redis cache-aside, TTL, eviction policy, hit ratio, app survives Redis outage |
| 🔲 | A07 CDN | nginx "edge" with `proxy_cache`, `Cache-Control`, versioned URLs, invalidation |
| 🔲 | A08 Stateless web tier | sessions in Redis, kill the server holding your session |
| 🔲 | A09 Data centers | two stacks ("eu", "us"), geo routing, data-center failover |
| 🔲 | A10 Message queue | RabbitMQ, slow jobs to workers, queue depth, scaling workers |
| 🔲 | A11 Logging, metrics, automation | Loki + Grafana, Prometheus, find the slow service from dashboards |
| 🔲 | A12 Database sharding | shard by `user_id`, resharding pain, hotspot keys, cross-shard queries |

### Track B: Design X, built small [4–15]

The book designs each system for millions of users; each kata builds its core mechanism small enough to run on a laptop.

| | Kata | Core mechanism |
|---|---|---|
| 🔲 | B01 Rate limiter [4] | nginx `limit_req`, then token bucket and sliding window in Redis + Lua shared by 3 servers |
| 🔲 | B02 Consistent hashing [5] | hash ring with virtual nodes; count moved keys vs `hash % N` |
| 🔲 | B03 Key-value store [6] | 3 nodes, N/W/R quorum, node failure, CAP trade-off, vector clocks |
| 🔲 | B04 Unique ID generator [7] | multi-master auto-increment vs UUID vs Snowflake, collisions under load |
| 🔲 | B05 URL shortener [8] | base62, Postgres + Redis, 301 vs 302 |
| 🔲 | B06 Web crawler [9] | crawl a local fake site: URL frontier, politeness, Bloom filter dedup, traps |
| 🔲 | B07 Notification system [10] | queues per channel, flaky providers, retries, dead-letter queue, idempotency |
| 🔲 | B08 News feed [11] | fanout-on-write vs fanout-on-read, the celebrity problem |
| 🔲 | B09 Chat system [12] | WebSockets through nginx, presence heartbeats, message ordering |
| 🔲 | B10 Search autocomplete [13] | trie vs Redis sorted sets, top-k, edge caching |
| 🔲 | B11 Video platform [14] | MinIO object storage, presigned uploads, ffmpeg transcoding workers, HLS |
| 🔲 | B12 File sync [15] | block upload, dedup by hash, delta sync, edit conflicts |

### Track C: Estimation and the interview framework [2–3]

| | Kata | |
|---|---|---|
| 🔲 | C01 Back-of-the-envelope | estimate QPS and storage, then measure the laptop stack and compare |
| 🔲 | C02 Design doc framework | a `DESIGN.md` template (requirements → high level → deep dive → wrap-up), written before each B kata |

### Track N: Networking underneath

What Docker does for you, built by hand with `ip`, `bridge` and `nft` (needs root), then with real routers in containerlab.

🔲 namespaces and veth cables · bridge as a switch · two subnets and a router · NAT · firewall between zones · VLANs · DHCP/DNS with dnsmasq · `tcpdump` · containerlab with FRR: static routes, OSPF, BGP, spine-leaf

### Track I: Incidents

A finished stack with a hidden fault and only a symptom to start from ("1 in 3 requests is slow"). Solved with logs: nginx timings, `pg_stat_activity`, slow query log, Redis `SLOWLOG`/`INFO`, `docker inspect` exit codes.

🔲 slow backend · restart loop / OOM kill · connections exhausted · missing index · cache never hits · replica lag · disk full

## Suggested order

A01 → A04 first; they set up the format and the tools. Then the rest of Track A, the incident katas once A11 gives you the observability tools, and Track B in book order with C02 before each one. Track N can be done any time; it explains the networks Compose has been building for you.

## Cleanup

```bash
for d in a*/; do (cd "$d" && docker compose down -v 2>/dev/null); done
docker image rm sdk-app
```
