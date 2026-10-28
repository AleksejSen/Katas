# Kata: Threading & Multiprocessing - Brief code, verbose comments
#
# REQUIREMENTS:
# - Python 3.10+
# - No external dependencies
#
# IMPORTS:
# - threading: Thread, Lock, Event, Condition
# - queue: thread-safe Queue (producer/consumer)
# - concurrent.futures: ThreadPoolExecutor / ProcessPoolExecutor (std::async analog)
# - multiprocessing: cpu_count
# - time: simulate work
#
# THE GIL: in standard CPython only one thread executes Python bytecode at a
# time. Threads still help for I/O-bound work (network, disk, sleep), where
# the GIL is released while waiting. For CPU-bound work, use processes
# (ProcessPoolExecutor) or a free-threaded build (python3.13t+).
#
# Key concepts:
# - threading.Thread: start / join, daemon threads
# - Race conditions: += on shared data is NOT atomic
# - Lock (with lock:), RLock, Event, Condition
# - queue.Queue: the idiomatic thread-safe channel, with sentinel shutdown
# - ThreadPoolExecutor: submit -> Future, map, as_completed
# - ProcessPoolExecutor for CPU-bound work (arguments must be picklable)

import threading
import time
from concurrent.futures import ProcessPoolExecutor, ThreadPoolExecutor, as_completed
from multiprocessing import cpu_count
from queue import Queue

print_lock = threading.Lock()  # Keep printed lines from interleaving


def log(msg: str) -> None:
    with print_lock:
        print(f"  [{threading.current_thread().name}] {msg}")


def is_prime(n: int) -> bool:
    # Top-level function: ProcessPoolExecutor needs to pickle it by name
    if n < 2:
        return False
    return all(n % d for d in range(2, int(n**0.5) + 1))


def fetch(url: str) -> str:
    time.sleep(0.2)  # Simulated network I/O - releases the GIL
    return f"{url} -> 200"


def main() -> None:
    print("=== Threading & Multiprocessing Kata ===\n")

    # === Basic threads ===
    print("--- Thread start/join ---")
    threads = [threading.Thread(target=log, args=(f"hello #{i}",), name=f"T{i}") for i in range(3)]
    for t in threads:
        t.start()
    for t in threads:
        t.join()  # Wait for completion (like std::thread::join)
    print()

    # === Race condition vs Lock ===
    print("--- Race condition vs Lock ---")
    counter = 0
    lock = threading.Lock()

    def unsafe(n: int) -> None:
        nonlocal counter
        for _ in range(n):
            value = counter  # read
            time.sleep(0)  # Yield: makes the race visible
            counter = value + 1  # write (another thread may have written in between)

    def safe(n: int) -> None:
        nonlocal counter
        for _ in range(n):
            with lock:  # Acquire/release automatically (lock_guard)
                counter += 1

    for fn in (unsafe, safe):
        counter = 0
        workers = [threading.Thread(target=fn, args=(1000,)) for _ in range(4)]
        for w in workers:
            w.start()
        for w in workers:
            w.join()
        print(f"  {fn.__name__:6}: counter = {counter} (expected 4000)")
    print()

    # === Producer / consumer with Queue ===
    # Queue does all locking internally. A sentinel (None) tells consumers to stop.
    print("--- Producer/consumer ---")
    q: Queue[int | None] = Queue(maxsize=5)  # Bounded: producer blocks when full
    results: list[int] = []

    def producer() -> None:
        for i in range(6):
            q.put(i)
        for _ in range(2):
            q.put(None)  # One sentinel per consumer

    def consumer() -> None:
        while (item := q.get()) is not None:
            with print_lock:
                results.append(item * item)
            q.task_done()
        q.task_done()

    workers = [threading.Thread(target=producer)] + [threading.Thread(target=consumer) for _ in range(2)]
    for w in workers:
        w.start()
    q.join()  # Block until every put() item has been task_done()'d
    print(f"  squares: {sorted(results)}\n")

    # === Event ===
    print("--- Event signalling ---")
    ready = threading.Event()

    def waiter() -> None:
        log("waiting for signal...")
        ready.wait()  # Blocks until set() (like atomic wait/notify)
        log("got signal!")

    t = threading.Thread(target=waiter, name="Waiter")
    t.start()
    time.sleep(0.05)
    log("setting event")
    ready.set()
    t.join()
    print()

    # === ThreadPoolExecutor: I/O-bound ===
    print("--- ThreadPoolExecutor (I/O bound) ---")
    urls = [f"https://example.com/page{i}" for i in range(8)]
    start = time.perf_counter()
    with ThreadPoolExecutor(max_workers=8) as pool:
        futures = {pool.submit(fetch, u): u for u in urls}  # submit -> Future
        for fut in as_completed(futures):  # Yields futures as they finish
            _ = fut.result()  # Re-raises any exception from the worker
    print(f"  8 x 0.2s fetches took {time.perf_counter() - start:.2f}s (not 1.6s)")
    with ThreadPoolExecutor() as pool:
        print(f"  pool.map keeps order: {list(pool.map(len, ['a', 'bbb', 'cc']))}\n")

    # === ProcessPoolExecutor: CPU-bound ===
    print("--- ProcessPoolExecutor (CPU bound) ---")
    numbers = range(1_000_000, 1_000_000 + 2000)
    with ProcessPoolExecutor(max_workers=min(4, cpu_count())) as pool:
        primes = sum(pool.map(is_prime, numbers, chunksize=250))
    print(f"  primes in range: {primes} (computed in {min(4, cpu_count())} processes)")
    print(f"  CPUs available: {cpu_count()}")


if __name__ == "__main__":
    # Required for ProcessPoolExecutor on platforms that spawn (Windows/macOS):
    # child processes import this module, and must not re-run main().
    main()
