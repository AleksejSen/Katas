# Kata: Threading & Multiprocessing - Brief code, verbose comments
#
# In standard CPython only one thread runs Python code at a time (the GIL).
# Threads still help when the work WAITS (network, disk, sleep). For heavy
# computing use processes.
#
# Key concepts:
# - Thread(target=fn, args=(...)).start(), then join() to wait for it
# - counter += 1 from several threads can lose updates: protect it with a Lock
# - queue.Queue passes work between threads safely
# - ThreadPoolExecutor runs many waiting tasks at once
# - ProcessPoolExecutor uses all CPU cores for heavy work
#
# THEORY
#
# Concurrency vs parallelism
#   Concurrency: several tasks in progress, taking turns. Parallelism: several
#   tasks running at the same instant on different CPU cores. Threads in
#   standard CPython give the first; processes give both.
#
# The GIL
#   CPython's Global Interpreter Lock lets one thread at a time run Python
#   bytecode; it protects reference counts and interpreter internals. A thread
#   releases it while blocked on I/O or sleep, inside many C extensions (numpy,
#   hashlib, zlib), and every switch interval (5 ms by default,
#   sys.getswitchinterval()). Since 3.14 the "free-threaded" build
#   (python3.14t, PEP 703/779) can run without a GIL, but most installs still
#   have one.
#
# The GIL does not make your code thread-safe
#   Threads can be switched between ANY two bytecodes. `counter += 1` is
#   several of them (load, add, store), so two threads can both load 5 and both
#   store 6: a race condition, one update lost. Protect read-modify-write with
#   a Lock (the critical section). `with lock:` releases the lock even if the
#   body raises.
#
# Lock pitfalls
#   Deadlock: thread 1 holds A and waits for B, thread 2 holds B and waits for
#   A. Always take locks in the same order and hold them briefly. An RLock can
#   be taken again by the thread that already holds it.
#
# Share by communicating
#   queue.Queue does its own locking. Passing work through queues avoids shared
#   state; a sentinel such as None tells a worker to stop.
#
# Processes
#   Each worker process has its own interpreter, memory and GIL, so CPU work
#   really runs in parallel. The cost: starting processes, and arguments and
#   results are PICKLED and sent through pipes. The function must therefore be
#   importable at module level and the data picklable; chunksize= sends work in
#   batches to save round trips.
#
# Start methods and the main guard
#   "spawn" (macOS, Windows) and "forkserver" (Linux default since 3.14) start
#   a fresh interpreter that IMPORTS your main module. Without `if __name__ ==
#   "__main__":` each worker would run the pool code again.
#
# Futures
#   pool.submit(fn, x) returns a Future: a placeholder for the result.
#   .result() waits and re-raises the worker's exception. map() keeps input
#   order; as_completed() yields futures as they finish.
#
# Choosing
#   Waiting (network, disk): threads or asyncio (kata 27). Computing:
#   processes, or a C library that releases the GIL.

import threading
import time
from concurrent.futures import ProcessPoolExecutor, ThreadPoolExecutor
from queue import Queue


def fetch(url: str) -> str:
    time.sleep(0.2)  # Pretend network wait
    return f"{url} -> 200"


def is_prime(n: int) -> bool:  # Top-level so other processes can find it
    return n > 1 and all(n % d for d in range(2, int(n ** 0.5) + 1))


counter = 0
lock = threading.Lock()


def unsafe_add(n: int) -> None:
    global counter
    for _ in range(n):
        value = counter
        time.sleep(0)       # Let another thread run here: makes the bug show
        counter = value + 1


def safe_add(n: int) -> None:
    global counter
    for _ in range(n):
        with lock:          # One thread at a time inside
            counter += 1


if __name__ == "__main__":  # Needed: worker processes import this file
    print("=== Threading & Multiprocessing Kata ===\n")

    for fn in (unsafe_add, safe_add):
        counter = 0
        threads = [threading.Thread(target=fn, args=(1000,)) for _ in range(4)]
        for t in threads:
            t.start()
        for t in threads:
            t.join()
        print(f"{fn.__name__:10}: counter = {counter} (expected 4000)")

    # Queue: a worker takes jobs until it gets the None "stop" signal
    jobs: Queue[int | None] = Queue()
    results = []

    def worker() -> None:
        while (item := jobs.get()) is not None:
            results.append(item * item)

    t = threading.Thread(target=worker)
    t.start()
    for i in range(5):
        jobs.put(i)
    jobs.put(None)
    t.join()
    print(f"\nqueue worker squares: {results}")

    start = time.perf_counter()
    with ThreadPoolExecutor(max_workers=8) as pool:
        pages = list(pool.map(fetch, [f"page{i}" for i in range(8)]))  # Keeps order
    print(f"8 fetches of 0.2s took {time.perf_counter() - start:.2f}s with threads")

    with ProcessPoolExecutor() as pool:
        primes = sum(pool.map(is_prime, range(1_000_000, 1_002_000), chunksize=250))
    print(f"primes counted in worker processes: {primes}")
