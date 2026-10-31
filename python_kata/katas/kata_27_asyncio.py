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
#
# THEORY
#
# Cooperative multitasking
#   All tasks share one thread, and a task gives up control only at an `await`.
#   Between two awaits nothing else runs, so many races from kata 26 can't
#   happen and fewer locks are needed. The flip side: one blocking call
#   (time.sleep, requests.get, heavy maths) freezes every task.
#
# The event loop
#   Keeps a queue of ready callbacks and a heap of timers, and asks the OS
#   which sockets are ready (epoll on Linux, kqueue on macOS) so it can wait on
#   thousands of them at once. Each turn: run what's ready, wait for I/O or the
#   next timer, wake the tasks that can continue.
#
# Coroutines
#   Calling an async def runs nothing; it returns a coroutine object, built on
#   the same pause/resume machinery as generators (kata 14). `await coro` runs
#   it to completion right there (sequential). Forgetting the await gives the
#   warning "coroutine ... was never awaited".
#
# Tasks
#   create_task() wraps a coroutine in a Task and schedules it, so it runs
#   concurrently with the code that created it. When a task awaits something
#   unfinished it is suspended; when that finishes, the loop resumes it. The
#   loop keeps only weak references to tasks: keep your own reference (or use a
#   TaskGroup) or a running task may be garbage collected.
#
# Cancellation
#   task.cancel() raises CancelledError inside the task at its current await.
#   Clean up with try/finally and let CancelledError propagate; swallowing it
#   breaks timeouts and TaskGroup, which are built on cancellation.
#
# Structured concurrency
#   A TaskGroup doesn't let its tasks outlive the `async with` block. If one
#   task fails, the others are cancelled and the errors arrive together as an
#   ExceptionGroup, handled with `except* SomeError:`.
#
# async with / async for
#   Use __aenter__/__aexit__ and __aiter__/__anext__, so setup, cleanup and
#   fetching the next item can await.
#
# Sync and async don't mix freely
#   Async code can call normal functions, but normal code can't await.
#   asyncio.run() is the bridge in; asyncio.to_thread() runs blocking code in a
#   worker thread without freezing the loop.
#
# asyncio vs threads
#   A task costs a few KB, a thread its own stack (often 8 MB reserved), so
#   asyncio scales to tens of thousands of connections. It needs async-aware
#   libraries, though (aiohttp, httpx, asyncpg).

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
