#!/usr/bin/env python3
"""Small load generator, standard library only.

Sends GET requests with C concurrent workers for a number of seconds and
reports throughput, latency percentiles, status codes and which servers
answered (read from the JSON "server" field or the X-Server header).

  python3 ../common/tools/load.py http://localhost:8080/
  python3 ../common/tools/load.py http://localhost:8080/cpu -c 8 -d 10
"""

import argparse
import json
import threading
import time
import urllib.error
import urllib.request
from collections import Counter


def worker(url, deadline, timeout, results, lock):
    while time.perf_counter() < deadline:
        t0 = time.perf_counter()
        server, status = "-", "error"
        try:
            with urllib.request.urlopen(url, timeout=timeout) as r:
                status, body = r.status, r.read()
                server = r.headers.get("X-Server") or json.loads(body).get("server", "-")
        except urllib.error.HTTPError as e:
            status, server = e.code, e.headers.get("X-Server") or "-"
        except Exception as e:  # refused, reset, timeout
            status = type(e).__name__
        with lock:
            results.append((time.perf_counter() - t0, status, server))


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("url")
    p.add_argument("-c", "--concurrency", type=int, default=4)
    p.add_argument("-d", "--duration", type=float, default=5, help="seconds")
    p.add_argument("-t", "--timeout", type=float, default=10, help="per request, seconds")
    a = p.parse_args()

    results, lock = [], threading.Lock()
    deadline = time.perf_counter() + a.duration
    threads = [threading.Thread(target=worker, args=(a.url, deadline, a.timeout, results, lock))
               for _ in range(a.concurrency)]
    t0 = time.perf_counter()
    for t in threads:
        t.start()
    for t in threads:
        t.join()
    elapsed = time.perf_counter() - t0

    if not results:
        print("no requests completed")
        return
    lat = sorted(r[0] * 1000 for r in results)
    pct = lambda q: lat[min(len(lat) - 1, int(q * len(lat)))]
    ok = sum(1 for r in results if r[1] == 200)
    print(f"{a.url}  concurrency={a.concurrency}  duration={elapsed:.1f}s")
    print(f"requests  {len(results)}  ok={ok}  failed={len(results) - ok}")
    print(f"rps       {len(results) / elapsed:.1f}")
    print(f"latency   p50={pct(.50):.0f}ms  p95={pct(.95):.0f}ms  p99={pct(.99):.0f}ms  max={lat[-1]:.0f}ms")
    print("status    " + "  ".join(f"{k}={v}" for k, v in Counter(str(r[1]) for r in results).most_common()))
    print("servers   " + "  ".join(f"{k}={v}" for k, v in sorted(Counter(r[2] for r in results).items())))


if __name__ == "__main__":
    main()
