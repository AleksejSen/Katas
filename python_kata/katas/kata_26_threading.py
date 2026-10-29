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
