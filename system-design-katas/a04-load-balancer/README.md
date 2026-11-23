# Kata A04: Load Balancer

A03 ended with three servers on three ports, and clients that had to pick one. A **load balancer** fixes that: clients talk to one public address, and the load balancer spreads the requests over a pool of private servers, skipping the ones that are down. In this kata nginx is the load balancer, and you make it survive servers that crash and servers that hang.

**Book:** *System Design Interview*, chapter 1, "Load balancer".
**Theory:** [LEARN.md](LEARN.md)

```
you ──► proxy :8080 ──► app1 / app2 / app3 ──► db
        (public)        (private)               (data)
```

## Setup

```bash
cd a04-load-balancer
docker compose up -d --build
```

You edit [`nginx.conf`](nginx.conf), the load balancer config. After every change, test and reload it:

```bash
docker compose exec proxy nginx -t && docker compose exec proxy nginx -s reload
```

Keep the proxy log open in a second terminal the whole time: `docker compose logs -f proxy`.

## The task

### Part 1: Reverse proxy

1. `curl localhost:8080/` a few times. Which server answers? Look at `nginx.conf` to see why.
2. The apps also publish ports 8001–8003, so `curl localhost:8001/` works. Anyone can bypass the load balancer. Remove the `ports:` from `app1`–`app3` and run `docker compose up -d`. Only the proxy may be public.
3. Look at `client` in the reply. That is the proxy's IP, not yours: the app cannot see who the real client is. Add `proxy_set_header` lines for `Host`, `X-Real-IP` and `X-Forwarded-For` (use `$proxy_add_x_forwarded_for`) and check that `forwarded_for` is filled in.

### Part 2: Load balancing

4. Add an `upstream backend { ... }` block with `app1:8000`, `app2:8000` and `app3:8000`, and `proxy_pass http://backend;`.
5. Run `for i in $(seq 9); do curl -s localhost:8080/ | jq -r .server; done`. Is it really round robin? If you see mostly `app1`, read about `zone` in [LEARN.md](LEARN.md) and fix it.
6. Make the log useful. The default log does not show which server answered. Add a `log_format` with at least `$upstream_addr`, `$upstream_status`, `$request_time` and `$upstream_response_time`, and use it in `access_log /var/log/nginx/access.log <name>;` inside `server`.
7. Run a load test and compare the `servers` line with the access log:
   `python3 ../common/tools/load.py http://localhost:8080/ -c 8 -d 5`

### Part 3: A server crashes

8. While a loop runs, stop a server:
   ```bash
   while true; do curl -s -o /dev/null -w "%{http_code} %{time_total}s\n" localhost:8080/; sleep 0.3; done
   docker compose stop app2          # in another terminal
   ```
   Do requests fail, or just get slow? How slow? Look at the proxy log and `docker compose logs proxy | grep error`.
9. Fix it so that no request fails *and* no request is slow:
   - `proxy_connect_timeout` so that nginx gives up on a dead server quickly
   - `proxy_next_upstream` so that the request is retried on another server
   - `max_fails` and `fail_timeout` on the `server` lines so that a dead server is skipped for a while
10. `docker compose start app2` and check that it gets traffic again. How long does that take, and why?

### Part 4: A server hangs

11. A crashed server is the easy case. Run `docker compose pause app2`. The container still exists and still accepts TCP connections, but never answers. This is what a deadlocked app or a long garbage-collector pause looks like. Repeat the loop from step 8. How long does a request to app2 take now?
12. Add `proxy_read_timeout` so that a hung server is detected within 2 s, and make sure the request is retried. `docker compose unpause app2` when done.
13. Find a retried request in the proxy log. What does `$upstream_addr` look like for it?

### Part 5: Algorithms (explore, no checks)

14. `curl "localhost:8080/slow?ms=1000"` takes 1 s. With `proxy_read_timeout 2s` it is fine, but what happens with `?ms=3000`? Why is choosing a timeout a trade-off?
15. Try the other algorithms and describe in `NOTES.md` what changes:
    - `server app1:8000 weight=3;` then count answers per server
    - `least_conn;` then run `load.py "http://localhost:8080/slow?ms=500" -c 6` while one server is also busy with `load.py "http://localhost:8080/cpu?work=200000" -c 2`
    - `ip_hash;` then curl 9 times. Why always the same server? Why would all your users land on one server if they came through a company proxy?
16. Remove the alternatives again (keep round robin) before running `verify.sh`.

## Verify

```bash
./verify.sh
```

The script reloads nginx, stops and pauses `app2`, and checks that no request fails.

## Useful commands

- `docker compose exec proxy nginx -t` check the config syntax
- `docker compose exec proxy nginx -s reload` apply the config without dropping connections
- `docker compose exec proxy nginx -T` print the full config nginx is running
- `docker compose logs -f proxy` access and error log (the image links both to stdout/stderr)
- `docker compose logs proxy --no-log-prefix | grep -o 'upstream=[^ ]*' | sort | uniq -c` requests per backend
- `docker compose stop|start|pause|unpause app2`

## Cleanup

```bash
docker compose down -v
```

The solution is in [`solution/`](solution/) (`nginx.conf` and `compose.yaml`).
