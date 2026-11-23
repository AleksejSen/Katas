# Learn: Load Balancer

The ideas behind this kata. The task is in [README.md](README.md).

## Concepts

- **Load balancer:** spreads incoming traffic over a pool of servers. In the book's chapter 1 design, users connect to the load balancer's **public IP**, while the web servers have only **private IPs** that are unreachable from the internet. That brings three benefits:
  - **Failover:** if server 1 goes offline, traffic goes to the others.
  - **Scaling:** if traffic grows, add servers to the pool and the load balancer starts using them.
  - **Security:** the app servers are not exposed. Only one hardened entry point is.
- **Reverse proxy:** a server that accepts requests for other servers and forwards them. nginx, HAProxy, Envoy and Traefik are common software proxies. Cloud versions are AWS ALB/NLB and GCP Load Balancing. A reverse proxy is also the natural place for TLS, caching (A07), rate limiting (B01) and logging.
- **L4 vs L7:** a *layer 4* load balancer forwards TCP connections without looking inside, so it is fast and protocol-agnostic. A *layer 7* load balancer understands HTTP, so it can route by path or header, retry requests, add headers and log URLs. nginx with `proxy_pass` is L7. nginx's `stream { }` module does L4.
- **Algorithms:**

  | Algorithm | nginx | Good for | Watch out |
  |---|---|---|---|
  | Round robin | default | equal servers, similar requests | ignores how busy a server is |
  | Weighted | `weight=3` | servers of different sizes | weights are static |
  | Least connections | `least_conn;` | requests with very different durations | needs shared state (`zone`) |
  | IP hash | `ip_hash;` | "sticky" clients without shared sessions | uneven when many users share one IP (NAT, company proxy) |
  | Consistent hash | `hash $request_uri consistent;` | caches, where the same key should hit the same server | covered in B02 |

- **`zone` and nginx workers:** nginx runs several worker processes (`worker_processes auto` = one per CPU core). Without a `zone`, each worker keeps its own round-robin counter and its own record of failed servers. A new connection lands on some worker, and every worker starts its rotation at the first server, so with short-lived connections like `curl` almost everything goes to `app1`. `zone backend 64k;` puts that state in shared memory, so all workers share one rotation and one view of which servers are down.
- **Two kinds of failure:**
  - *Crashed server:* nothing is listening. On a LAN, connecting to an IP that has disappeared waits for ARP to time out (about 3 s) before failing with "No route to host". If the host is up but the port is closed, it fails immediately with "connection refused". `proxy_connect_timeout` (default **60 s**) bounds the first case.
  - *Hung server:* the kernel still completes the TCP handshake, so the connection succeeds, but the app never sends a reply. Only `proxy_read_timeout` (default **60 s**) catches it. This is the more dangerous failure, because a naive health check that only opens a TCP connection says the server is fine.
- **Retries (`proxy_next_upstream`):** when one server fails, nginx sends the same request to the next one. The default is `error timeout`. Adding `http_502 http_503` also retries on those responses. Retries are only safe for **idempotent** requests (GET, PUT, DELETE). Since 1.9.13, nginx does not retry non-idempotent requests (POST, PATCH) by default, because the first server may already have done the work, and a retried payment is charged twice. Always cap retries with `proxy_next_upstream_tries`.
- **Passive health checks (`max_fails`, `fail_timeout`):** after `max_fails` failures within `fail_timeout`, nginx skips the server for `fail_timeout`, then tries it again with real traffic. Open-source nginx only has these *passive* checks. *Active* checks, where the load balancer polls `/health` on its own, are in HAProxy, Envoy, nginx Plus and all cloud load balancers.
- **Timeouts are a trade-off:** a 2 s read timeout detects hung servers quickly, but it also kills legitimate slow requests (step 14), which are then retried on every server, multiplying the load. Choose timeouts per endpoint, based on the latency you measured (p99), not by guessing.
- **The load balancer is now the SPOF:** one nginx in front of everything is a new single point of failure. Real setups run two or more load balancers with a floating IP (keepalived/VRRP), DNS with several A records, or a cloud LB that is redundant internally.
- **DNS at startup:** open-source nginx resolves `app2` once, when it loads the config. If `app2` does not exist at that moment, nginx refuses to start ("host not found in upstream"). If app2 comes back with a new IP, nginx keeps using the old one until a reload. Fixes: reload after changes, or (nginx ≥ 1.27.3) `resolver 127.0.0.11;` in `http` plus `server app2:8000 resolve;` in the upstream.

## Questions to answer in NOTES.md

1. Why must the app servers have no public ports once there is a load balancer?
2. Explain the difference between a crashed and a hung server, and which nginx setting handles each.
3. Why is retrying a `POST /payments` dangerous? How do real APIs make it safe? (Search for "idempotency key".)
4. After `docker compose start app2`, how long until it receives traffic again, and which setting decides that?
5. What is the single point of failure now, and how would you remove it?

## Commands

### `nginx -t`, `nginx -s reload`, `nginx -T`

`-t` checks the syntax and that every upstream host resolves. `-s reload` starts new workers with the new config and lets the old ones finish their requests, so no connection is dropped. `-T` prints the complete running config, including every included file.

### Useful nginx variables for logs

| Variable | Meaning |
|---|---|
| `$upstream_addr` | backend(s) tried, comma-separated after a retry |
| `$upstream_status` | status from each backend, for example `504, 200` |
| `$request_time` | total time from first byte in to last byte out, in seconds |
| `$upstream_response_time` | time spent waiting for each backend |
| `$upstream_connect_time` | time to open the TCP connection |
| `$remote_addr`, `$http_x_forwarded_for` | client address, and the forwarding chain |

### Reading the log

```bash
# requests per backend
docker compose logs proxy --no-log-prefix | grep -o 'upstream=[^ ]*' | sort | uniq -c
# slowest requests (needs rt= in your log_format)
docker compose logs proxy --no-log-prefix | grep -o 'rt=[0-9.]*.*' | sort -t= -k2 -rn | head
# retried requests
docker compose logs proxy --no-log-prefix | grep ':8000, '
```
