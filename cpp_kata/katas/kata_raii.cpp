// Kata: RAII (Resource Acquisition Is Initialization) - Compact version
// Concepts: Resource management, automatic cleanup, exception safety, scope guard (C++17 CTAD)

#include <iostream>
#include <fstream>
#include <memory>
#include <vector>
#include <mutex>
#include <string>
#include <stdexcept>
#include <utility>
#include <cstdio>

// RAII for file handling
class FileHandler {
public:
    explicit FileHandler(const std::string& filename) {
        file_.open(filename);
        if (!file_.is_open()) {
            throw std::runtime_error("Failed to open file");
        }
        std::cout << "File opened: " << filename << "\n";
    }
    
    ~FileHandler() {
        if (file_.is_open()) {
            file_.close();
            std::cout << "File closed automatically\n";
        }
    }
    
    void write(const std::string& content) {
        file_ << content;
    }
    
    // Disable copy
    FileHandler(const FileHandler&) = delete;
    FileHandler& operator=(const FileHandler&) = delete;
    
    // Enable move
    FileHandler(FileHandler&& other) noexcept : file_(std::move(other.file_)) {}
    FileHandler& operator=(FileHandler&& other) noexcept {
        file_ = std::move(other.file_);  // ofstream move-assign closes our current file first
        return *this;
    }
    
private:
    std::ofstream file_;
};

// RAII for dynamic memory (modern approach with std::vector)
class ArrayWrapper {
public:
    explicit ArrayWrapper(size_t size) : data_(size) {
        std::cout << "Array of size " << data_.size() << " allocated\n";
    }
    
    ~ArrayWrapper() {
        std::cout << "Array deallocated automatically\n";
    }
    
    int& operator[](size_t index) { return data_[index]; }
    size_t size() const { return data_.size(); }
    
    // Disable copy
    ArrayWrapper(const ArrayWrapper&) = delete;
    ArrayWrapper& operator=(const ArrayWrapper&) = delete;
    
private:
    std::vector<int> data_;
};

// RAII using smart pointers
class Resource {
public:
    Resource() { std::cout << "Resource acquired\n"; }
    ~Resource() { std::cout << "Resource released\n"; }
    void use() { std::cout << "Using resource\n"; }
};

// RAII for lock management (std::lock_guard)
class LockGuard {
public:
    explicit LockGuard(std::mutex& mutex) : mutex_(mutex) {
        mutex_.lock();
        std::cout << "Lock acquired\n";
    }
    
    ~LockGuard() {
        mutex_.unlock();
        std::cout << "Lock released automatically\n";
    }
    
    // Disable copy
    LockGuard(const LockGuard&) = delete;
    LockGuard& operator=(const LockGuard&) = delete;
    
private:
    std::mutex& mutex_;
};

// Scope guard: runs a callable on scope exit (normal or via exception) unless dismissed
template <typename F>
class ScopeGuard {
public:
    explicit ScopeGuard(F f) : f_(std::move(f)) {}
    ~ScopeGuard() { if (active_) f_(); }
    void dismiss() noexcept { active_ = false; }
    
    ScopeGuard(const ScopeGuard&) = delete;
    ScopeGuard& operator=(const ScopeGuard&) = delete;
    
private:
    F f_;
    bool active_ = true;
};

void demonstrate_raii() {
    std::cout << "=== Manual Resource Management ===\n";
    
    // Manual (bad) way
    int* manual_ptr = new int(42);
    // If exception occurs here, memory leak!
    delete manual_ptr;
    
    std::cout << "\n=== RAII with Smart Pointer ===\n";
    
    // RAII (good) way with smart pointer
    auto smart_ptr = std::make_unique<int>(42);
    // Automatic cleanup even if exception occurs
}

void demonstrate_file_raii() {
    std::cout << "\n=== RAII for File Handling ===\n";
    
    {
        FileHandler file("test_raii.txt");
        file.write("Hello, RAII!");
        // File automatically closed when leaving scope
    }
    std::cout << "File handler out of scope\n";
}

void demonstrate_custom_raii() {
    std::cout << "\n=== Custom RAII Class ===\n";
    
    {
        ArrayWrapper arr(5);
        arr[0] = 10;
        arr[1] = 20;
        // Array automatically deallocated when leaving scope
    }
    std::cout << "Array wrapper out of scope\n";
}

void demonstrate_smart_pointer_raii() {
    std::cout << "\n=== RAII with Smart Pointers ===\n";
    
    {
        auto resource = std::make_unique<Resource>();
        resource->use();
        // Resource automatically released when leaving scope
    }
    std::cout << "Smart pointer out of scope\n";
}

void demonstrate_lock_raii() {
    std::cout << "\n=== RAII for Lock Management ===\n";
    
    std::mutex test_mutex;
    {
        LockGuard lock(test_mutex);
        std::cout << "Critical section\n";
        // Lock automatically released when leaving scope
    }
    std::cout << "Lock guard out of scope\n";
    
    // Using std::lock_guard (standard library)
    {
        std::lock_guard<std::mutex> std_lock(test_mutex);
        std::cout << "Using std::lock_guard\n";
    }
}

void demonstrate_scope_guard() {
    std::cout << "\n=== Scope Guard Pattern ===\n";
    
    // Normal exit: guard runs cleanup automatically (CTAD deduces F)
    {
        std::cout << "Entering scope\n";
        ScopeGuard guard([] { std::cout << "Cleanup on scope exit\n"; });
        std::cout << "Inside scope\n";
    }
    std::cout << "Scope exited\n";
    
    // Exit via exception: cleanup still runs during stack unwinding
    try {
        ScopeGuard guard([] { std::cout << "Cleanup during unwinding\n"; });
        throw std::runtime_error("something failed");
    } catch (const std::exception& e) {
        std::cout << "Caught: " << e.what() << "\n";
    }
    
    // Dismissed guard: commit succeeded, no rollback
    {
        ScopeGuard rollback([] { std::cout << "Rollback (should not print)\n"; });
        std::cout << "Commit succeeded\n";
        rollback.dismiss();
    }
}

int main() {
    demonstrate_raii();
    demonstrate_file_raii();
    demonstrate_custom_raii();
    demonstrate_smart_pointer_raii();
    demonstrate_lock_raii();
    demonstrate_scope_guard();
    
    std::remove("test_raii.txt");  // clean up the demo file
    
    return 0;
}