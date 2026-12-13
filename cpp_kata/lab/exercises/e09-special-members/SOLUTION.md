# Solution: special member functions

The full file is in `exercises/e09-special-members/solution/task.hpp`.

## Task 1: constructor and destructor

```cpp
explicit Buffer(std::size_t n) : size_(n), data_(n ? alloc(n) : nullptr) {}
~Buffer() { delete[] data_; }
```

## Task 2: copy constructor

```cpp
Buffer(const Buffer& other) : size_(other.size_), data_(other.size_ ? alloc(other.size_) : nullptr) {
    for (std::size_t i = 0; i < size_; ++i) data_[i] = other.data_[i];
}
```

## Task 3: copy-and-swap

```cpp
Buffer& operator=(const Buffer& other) {
    Buffer tmp(other);
    swap(*this, tmp);
    return *this;
}
friend void swap(Buffer& a, Buffer& b) noexcept {
    std::swap(a.size_, b.size_);
    std::swap(a.data_, b.data_);
}
```

If `alloc()` throws, the copy constructor of `tmp` stops. `*this` did not
change. The destructor of `tmp` frees the old memory of `*this`.

## Tasks 4 and 5: moves

```cpp
Buffer(Buffer&& other) noexcept
    : size_(std::exchange(other.size_, 0)), data_(std::exchange(other.data_, nullptr)) {}

Buffer& operator=(Buffer&& other) noexcept {
    if (this != &other) {
        delete[] data_;
        size_ = std::exchange(other.size_, 0);
        data_ = std::exchange(other.data_, nullptr);
    }
    return *this;
}
```

Without the `this != &other` test, a self-move deletes the memory and then
takes the freed pointer.

## Task 6: Record

```cpp
Record(Record&& other) noexcept : name(std::move(other.name)), buf(std::move(other.buf)) {}
Record& operator=(Record&& other) noexcept {
    name = std::move(other.name);
    buf = std::move(other.buf);
    return *this;
}
```

The starter wrote `buf(other.buf)`. `other` has a name, so `other.buf` is an
lvalue, and the `Buffer` copy constructor ran. In e10 you write these two
lines as `= default`.

## Task 7: answers

| File | Answer | Why |
|------|--------|-----|
| q1 | `copy-ctor` | `T b = a;` makes a new object from an lvalue. The `=` is not an assignment. |
| q2 | `copy-assign` | `c` exists. `c = a` assigns. |
| q3 | `move-ctor` | `std::move(a)` is an rvalue. |
| q4 | `none` | Guaranteed copy elision: `make()` makes the object directly in `e`. |
| q5 | `copy-ctor` | `std::move(k)` is a `const T&&`. Only `const T&` can bind to it. |
| q6 | `copy-ctor` | `r` has a name. Thus `r` is an lvalue. |
