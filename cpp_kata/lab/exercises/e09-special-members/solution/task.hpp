// e09: special member functions. All tasks are in this file.
// Do not change the public interface.
#pragma once

#include <cstddef>
#include <new>
#include <stdexcept>
#include <string>
#include <utility>

// A fixed-size array of int that owns its memory (a small std::vector).
class Buffer {
public:
    // Each allocation increments this counter. The tests read it.
    static inline int allocations = 0;
    // If true, the next allocation throws std::bad_alloc (then it is false again).
    static inline bool fail_next_alloc = false;

    // [task 1] Allocate n ints with the value 0. Use alloc(). For n == 0,
    //          do not allocate: data_ stays nullptr. The destructor frees the memory.
    explicit Buffer(std::size_t n) : size_(n), data_(n ? alloc(n) : nullptr) {}
    ~Buffer() { delete[] data_; }

    // [task 2] Copy constructor: a deep copy. The copy has its own memory.
    Buffer(const Buffer& other) : size_(other.size_), data_(other.size_ ? alloc(other.size_) : nullptr) {
        for (std::size_t i = 0; i < size_; ++i) data_[i] = other.data_[i];
    }

    // [task 3] Copy assignment with copy-and-swap. If the allocation throws,
    //          *this does not change (the strong guarantee). Write swap() too.
    Buffer& operator=(const Buffer& other) {
        Buffer tmp(other);
        swap(*this, tmp);
        return *this;
    }
    friend void swap(Buffer& a, Buffer& b) noexcept {
        std::swap(a.size_, b.size_);
        std::swap(a.data_, b.data_);
    }

    // [task 4] Move constructor: take the memory of other. Do not allocate.
    //          other becomes empty (size 0, no memory). It is noexcept.
    Buffer(Buffer&& other) noexcept
        : size_(std::exchange(other.size_, 0)), data_(std::exchange(other.data_, nullptr)) {}

    // [task 5] Move assignment: free the old memory, then take the memory of
    //          other. It is noexcept. A self-move must not break the Buffer.
    Buffer& operator=(Buffer&& other) noexcept {
        if (this != &other) {
            delete[] data_;
            size_ = std::exchange(other.size_, 0);
            data_ = std::exchange(other.data_, nullptr);
        }
        return *this;
    }

    // [end]
    std::size_t size() const { return size_; }
    const int* data() const { return data_; }
    int get(std::size_t i) const { return data_[i]; }
    void set(std::size_t i, int v) { data_[i] = v; }

private:
    static int* alloc(std::size_t n) {
        ++allocations;
        if (std::exchange(fail_next_alloc, false)) throw std::bad_alloc();
        return new int[n]{};
    }

    std::size_t size_ = 0;
    int* data_ = nullptr;
};

// A named Buffer. The destructor counts the destroyed records. Because of
// the destructor, the compiler does not make the move operations.
struct Record {
    static inline int destroyed = 0;

    std::string name;
    Buffer buf;

    Record(std::string n, std::size_t size) : name(std::move(n)), buf(size) {}
    ~Record() { ++destroyed; }
    Record(const Record&) = default;
    Record& operator=(const Record&) = default;

    // [task 6] Write the move constructor and the move assignment by hand.
    //          Move each member. Both are noexcept. Rule: no "= default".
    Record(Record&& other) noexcept : name(std::move(other.name)), buf(std::move(other.buf)) {}
    Record& operator=(Record&& other) noexcept {
        name = std::move(other.name);
        buf = std::move(other.buf);
        return *this;
    }
};
