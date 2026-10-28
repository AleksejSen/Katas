# Kata: asyncio - Brief code, verbose comments
#
# REQUIREMENTS:
# - Python 3.11+ (TaskGroup, asyncio.timeout)
# - No external dependencies
#
# IMPORTS:
# - asyncio: event loop, tasks, queues, timeouts, streams
# - time: measure concurrency
#
# asyncio runs many tasks concurrently on ONE thread. A coroutine pauses at
# each `await`, letting the event loop run other tasks while it waits for
# I/O. Great for thousands of network connections; useless for CPU-bound
# work (that blocks the loop - offload it with asyncio.to_thread or processes).
#
# Key concepts:
# - async def creates a coroutine function; calling it creates a coroutine object
# - await suspends until the awaited thing completes
# - asyncio.run(): entry point that creates and runs the event loop
# - Concurrency: create_task, gather, TaskGroup (structured concurrency)
# - Timeouts and cancellation: asyncio.timeout, task.cancel(), CancelledError
# - asyncio.Queue for producer/consumer; Semaphore to limit concurrency
# - async with / async for; asyncio.to_thread for blocking calls
# - Never call time.sleep() or blocking I/O inside a coroutine

import asyncio
import time
from collections.abc import AsyncIterator


async def fetch(name: str, delay: float) -> str:
    print(f"  start {name}")
    await asyncio.sleep(delay)  # Non-blocking: loop runs other tasks meanwhile
    print(f"  done  {name}")
    return f"{name}:{delay}"


async def failing(delay: float) -> None:
    await asyncio.sleep(delay)
    raise ValueError("task failed")


async def ticker(label: str) -> AsyncIterator[str]:
    # === Async generator: used with `async for` ===
    for i in range(3):
        await asyncio.sleep(0.01)
        yield f"{label}-{i}"



def blocking_io() -> str:
    time.sleep(0.1)  # A blocking library call (e.g. legacy DB driver)
    return "blocking result"


async def main() -> None:
    print("=== asyncio Kata ===\n")

    # === Sequential vs concurrent ===
    print("--- Sequential awaits ---")
    start = time.perf_counter()
    await fetch("a", 0.1)
    await fetch("b", 0.1)
    print(f"  took {time.perf_counter() - start:.2f}s\n")

    print("--- gather (concurrent) ---")
    start = time.perf_counter()
    results = await asyncio.gather(fetch("x", 0.1), fetch("y", 0.2), fetch("z", 0.15))
    print(f"  results (in argument order): {results}")
    print(f"  took {time.perf_counter() - start:.2f}s (≈ the slowest, not the sum)\n")

    # === TaskGroup (3.11): structured concurrency ===
    # All tasks finish before the block exits. If one fails, the others are
    # cancelled and errors are raised together as an ExceptionGroup.
    print("--- TaskGroup ---")
    async with asyncio.TaskGroup() as tg:
        t1 = tg.create_task(fetch("tg1", 0.05))
        t2 = tg.create_task(fetch("tg2", 0.02))
    print(f"  {t1.result()}, {t2.result()}")
    try:
        async with asyncio.TaskGroup() as tg:
            tg.create_task(fetch("slow", 1.0))
            tg.create_task(failing(0.05))
    except* ValueError as eg:
        print(f"  TaskGroup failed: {eg.exceptions[0]!r}; 'slow' was cancelled\n")

    # === Timeouts ===
    print("--- Timeouts & cancellation ---")
    try:
        async with asyncio.timeout(0.05):
            await asyncio.sleep(1)
    except TimeoutError:
        print("  asyncio.timeout fired")

    task = asyncio.create_task(asyncio.sleep(10))
    await asyncio.sleep(0)  # Let it start
    task.cancel()
    try:
        await task
    except asyncio.CancelledError:
        print(f"  task cancelled: {task.cancelled()}\n")

    # === Queue: producer / consumer ===
    print("--- asyncio.Queue ---")
    queue: asyncio.Queue[int] = asyncio.Queue()
    processed: list[int] = []

    async def producer() -> None:
        for i in range(5):
            await queue.put(i)

    async def worker() -> None:
        while True:
            item = await queue.get()
            processed.append(item * 10)
            queue.task_done()

    workers = [asyncio.create_task(worker()) for _ in range(2)]
    await producer()
    await queue.join()  # Wait until all items processed
    for w in workers:
        w.cancel()  # Workers loop forever; cancel them when done
    print(f"  processed: {sorted(processed)}\n")

    # === Semaphore: limit concurrency ===
    print("--- Semaphore (max 2 at once) ---")
    sem = asyncio.Semaphore(2)
    active = 0
    peak = 0

    async def limited(i: int) -> None:
        nonlocal active, peak
        async with sem:
            active += 1
            peak = max(peak, active)
            await asyncio.sleep(0.02)
            active -= 1

    await asyncio.gather(*(limited(i) for i in range(6)))
    print(f"  peak concurrency: {peak}\n")

    # === async for, to_thread ===
    print("--- async for / to_thread ---")
    print(f"  async generator: {[x async for x in ticker('tick')]}")
    # Run blocking code in a thread so the event loop stays responsive
    result = await asyncio.to_thread(blocking_io)
    print(f"  to_thread: {result}")


if __name__ == "__main__":
    asyncio.run(main())
