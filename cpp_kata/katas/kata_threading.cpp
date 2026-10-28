// Kata: Threading - Brief code, verbose comments
//
// BUILD REQUIREMENTS:
// - C++20 standard (std::atomic::wait, std::atomic::notify_one)
// - Threading support required
// - CMake: find_package(Threads REQUIRED) and target_link_libraries(... Threads::Threads)
// - Manual compilation: -pthread flag required
// - Compiler flags: -std=c++20 -pthread
//
// IMPORTS:
// - <iostream>: Console output
// - <thread>: std::thread for thread creation and management
// - <mutex>: std::mutex, std::lock_guard for mutual exclusion
// - <future>: std::async, std::future for async task management
// - <atomic>: std::atomic for lock-free operations
// - <queue>: std::queue for thread-safe queue implementation
// - <condition_variable>: std::condition_variable for thread synchronization
// - <optional>: std::optional as try_pop's "maybe a value" result
//
// Threading enables concurrent execution of code. Essential for:
// - Parallel processing of independent tasks
// - Responsive UI (background work)
// - Utilizing multi-core processors
//
// Key concepts:
// - std::thread: Basic thread creation and management
// - std::mutex: Mutual exclusion for shared data protection
// - std::atomic: Lock-free operations on simple types
// - std::condition_variable: Thread synchronization via waiting/notify
// - std::async/std::future: High-level async task management
// - Thread-safe data structures: Protecting shared containers

#include <iostream>
#include <thread>
#include <mutex>
#include <future>
#include <atomic>
#include <queue>
#include <condition_variable>
#include <optional>

std::mutex cout_mutex; // Protect std::cout (not thread-safe by default)

// === Thread-Safe Queue ===
// Critical pattern: Protecting shared data structures with mutex + condition variable.
// - push: Lock mutex, add data, notify one waiting thread
// - pop: Lock mutex, wait until data available, remove data
// - try_pop: Lock mutex, return immediately if empty (non-blocking)
template<typename T>
class ThreadSafeQueue {
public:
    void push(T value) {
        std::lock_guard<std::mutex> lock(mutex_);
        queue_.push(std::move(value));
        cond_.notify_one(); // Wake one waiting consumer
    }
    
    T pop() {
        std::unique_lock<std::mutex> lock(mutex_);
        cond_.wait(lock, [this] { return !queue_.empty(); }); // Wait for data
        T value = std::move(queue_.front());
        queue_.pop();
        return value;
    }
    
    std::optional<T> try_pop() {
        std::lock_guard<std::mutex> lock(mutex_);
        if (queue_.empty()) return std::nullopt; // Don't block
        T value = std::move(queue_.front());
        queue_.pop();
        return value;
    }
    
private:
    std::mutex mutex_;
    std::queue<T> queue_;
    std::condition_variable cond_;
};

// === Basic Thread Creation ===
// Threads execute functions independently. Always join() or detach() to avoid UB.
void worker(int id) {
    std::lock_guard<std::mutex> lock(cout_mutex);
    std::cout << "Worker " << id << " running\n";
}

// === Producer-Consumer Pattern ===
// Classic concurrency pattern: Producers add to queue, consumers remove.
// Thread-safe queue handles synchronization automatically.
void producer(ThreadSafeQueue<int>& q, int id) {
    for (int i = 0; i < 3; ++i) {
        q.push(id * 10 + i);
        std::lock_guard<std::mutex> lock(cout_mutex);
        std::cout << "Prod " << id << " pushed " << id * 10 + i << "\n";
    }
}

void consumer(ThreadSafeQueue<int>& q, int id) {
    for (int i = 0; i < 3; ++i) {
        int val = q.pop();
        std::lock_guard<std::mutex> lock(cout_mutex);
        std::cout << "Cons " << id << " popped " << val << "\n";
    }
}

int main() {
    std::cout << "=== Threading Kata ===\n\n";
    
    // === Basic Threads ===
    // Create threads with function and arguments. join() waits for completion.
    std::thread t1(worker, 1);
    std::thread t2(worker, 2);
    t1.join();
    t2.join();
    
    // === Mutex Synchronization ===
    // Protect shared data with mutex. lock_guard is RAII (auto-unlocks on scope exit).
    int counter = 0;
    std::mutex counter_mutex;
    
    auto increment = [&counter, &counter_mutex]() {
        for (int i = 0; i < 1000; ++i) {
            std::lock_guard<std::mutex> lock(counter_mutex);
            counter++; // Protected increment
        }
    };
    
    std::thread t3(increment);
    std::thread t4(increment);
    t3.join(); t4.join();
    std::cout << "Counter: " << counter << " (should be 2000)\n\n";
    
    // === Atomics ===
    // Lock-free operations on simple types. Faster than mutex for simple counters.
    // Memory order: relaxed (no ordering guarantees), suitable for simple counters.
    std::atomic<int> atomic_counter{0};
    
    auto atomic_inc = [&atomic_counter]() {
        for (int i = 0; i < 1000; ++i) {
            atomic_counter.fetch_add(1, std::memory_order_relaxed);
        }
    };
    
    std::thread t5(atomic_inc);
    std::thread t6(atomic_inc);
    t5.join(); t6.join();
    std::cout << "Atomic counter: " << atomic_counter.load() << "\n\n";
    
    // === C++20 Atomic Wait/Notify ===
    // Efficient thread synchronization without mutex. Thread waits on atomic value.
    // Useful for simple flags and condition signaling.
    std::atomic<bool> ready{false};
    
    std::thread waiter([&ready]() {
        ready.wait(false); // Wait until ready != false
        std::lock_guard<std::mutex> lock(cout_mutex);
        std::cout << "Waiter woke up!\n";
    });
    
    std::thread notifier([&ready]() {
        ready.store(true);
        ready.notify_one(); // Wake one waiting thread
    });
    
    waiter.join(); notifier.join();
    
    // === Thread-Safe Queue (Producer-Consumer) ===
    // Demonstrates classic pattern with mutex + condition variable.
    ThreadSafeQueue<int> queue;
    
    std::thread p1(producer, std::ref(queue), 1);
    std::thread p2(producer, std::ref(queue), 2);
    std::thread c1(consumer, std::ref(queue), 1);
    std::thread c2(consumer, std::ref(queue), 2);
    
    p1.join(); p2.join(); c1.join(); c2.join();
    
    // Non-blocking pop: all 6 items consumed, so this returns std::nullopt
    if (auto v = queue.try_pop()) std::cout << "try_pop got " << *v << "\n";
    else std::cout << "try_pop: queue empty\n";
    
    // === Async and Future ===
    // High-level async task management. Returns future for result retrieval.
    // std::launch::async: Run in new thread (vs deferred for lazy evaluation).
    auto future = std::async(std::launch::async, []() {
        return 42; // Compute result asynchronously
    });
    
    std::cout << "Async result: " << future.get() << "\n"; // Blocks until ready
    
    return 0;
}