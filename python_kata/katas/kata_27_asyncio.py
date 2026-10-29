# Kata: asyncio - Brief code, verbose comments
#
# REQUIREMENTS:
# - Python 3.11+ (TaskGroup, asyncio.timeout)
#
# asyncio runs many tasks on ONE thread. A coroutine pauses at each `await`,
# and the event loop runs other tasks while it waits. Good for lots of I/O
# (network), useless for CPU-heavy work.
#
# Key concepts:
# - async def makes a coroutine; await pauses it until the result is ready
# - asyncio.run(main()) starts the event loop
# - gather / TaskGroup run coroutines concurrently
# - asyncio.timeout cancels work that takes too long
# - asyncio.Queue for producer/consumer
# - Never time.sleep() in a coroutine: it blocks every task. Use asyncio.to_thread

import asyncio
import time


async def fetch(name: str, delay: float) -> str:
    await asyncio.sleep(delay)  # Pretend network call; other tasks run meanwhile
    return f"{name} after {delay}s"


async def main() -> None:
    print("=== asyncio Kata ===\n")

    # Sequential: each await waits for the previous one
    start = time.perf_counter()
    await fetch("a", 0.1)
    await fetch("b", 0.1)
    print(f"sequential: {time.perf_counter() - start:.2f}s")

    # Concurrent: total time = the slowest, not the sum
    start = time.perf_counter()
    results = await asyncio.gather(fetch("x", 0.1), fetch("y", 0.2))
    print(f"gather:     {time.perf_counter() - start:.2f}s -> {results}")

    # TaskGroup: waits for all tasks when the block ends; if one fails, the rest are cancelled
    async with asyncio.TaskGroup() as tg:
        t1 = tg.create_task(fetch("t1", 0.05))
        t2 = tg.create_task(fetch("t2", 0.02))
    print(f"TaskGroup:  {t1.result()}, {t2.result()}")

    # Timeout
    try:
        async with asyncio.timeout(0.05):
            await fetch("slow", 1)
    except TimeoutError:
        print("timeout:    'slow' was cancelled")

    # Queue: a producer puts items, a worker takes them
    queue: asyncio.Queue[int] = asyncio.Queue()

    async def worker() -> None:
        while True:
            item = await queue.get()
            print(f"worker got {item}")
            queue.task_done()

    task = asyncio.create_task(worker())  # Starts running at the next await
    for i in range(3):
        await queue.put(i)
    await queue.join()  # Wait until every item is marked done
    task.cancel()       # The worker loops forever; stop it

    # Blocking call (old library, time.sleep): run it in a thread
    result = await asyncio.to_thread(time.sleep, 0.05)
    print(f"to_thread:  returned {result}")


if __name__ == "__main__":
    asyncio.run(main())
