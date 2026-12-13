# Learn: special member functions

---

## 1. The six special member functions

```cpp
class T {
public:
    T();                              // default constructor
    T(const T& other);                // copy constructor
    T(T&& other) noexcept;            // move constructor
    T& operator=(const T& other);     // copy assignment
    T& operator=(T&& other) noexcept; // move assignment
    ~T();                             // destructor
};
```

If you do not declare them, the compiler makes them when it can. The
compiler version copies or moves each member, in declaration order.

## 2. Why a class with a raw pointer needs them

```cpp
class Buffer {
    int* data_;
public:
    explicit Buffer(std::size_t n) : data_(new int[n]{}) {}
    ~Buffer() { delete[] data_; }
};

Buffer a(10);
Buffer b = a;   // the compiler copy: b.data_ == a.data_
                // at the end: delete[] two times -> crash
```

The compiler copies the pointer, not the array. This is a **shallow copy**.
A class that owns memory must make a **deep copy**: new memory with the
same values.

## 3. Copy

```cpp
Buffer(const Buffer& o) : size_(o.size_), data_(new int[o.size_]) {
    std::copy_n(o.data_, size_, data_);
}
```

Copy assignment must also free the old memory. The simple version has
two problems:

```cpp
Buffer& operator=(const Buffer& o) {
    delete[] data_;                  // 1. self-assignment: o.data_ is gone now
    data_ = new int[o.size_];        // 2. if new throws, data_ points to freed memory
    ...
}
```

### Copy-and-swap

```cpp
Buffer& operator=(const Buffer& o) {
    Buffer tmp(o);        // the copy can throw: *this does not change
    swap(*this, tmp);     // swap cannot throw
    return *this;         // tmp is destroyed and frees the old memory
}
friend void swap(Buffer& a, Buffer& b) noexcept {
    std::swap(a.size_, b.size_);
    std::swap(a.data_, b.data_);
}
```

This gives the **strong guarantee**: the operation succeeds, or nothing
changes. Self-assignment is safe too. The cost: it always allocates, also
when the old memory is large enough.

## 4. Move

A move takes the resource of an object that the caller does not need
again. It does not allocate.

```cpp
Buffer(Buffer&& o) noexcept
    : size_(std::exchange(o.size_, 0)), data_(std::exchange(o.data_, nullptr)) {}

Buffer& operator=(Buffer&& o) noexcept {
    if (this != &o) {
        delete[] data_;
        size_ = std::exchange(o.size_, 0);
        data_ = std::exchange(o.data_, nullptr);
    }
    return *this;
}
```

- The moved-from object must stay **valid**: its destructor runs, and you
  can assign a new value to it. Usually it becomes empty.
- Make moves `noexcept`. `std::vector` moves its elements when it grows only
  if the move constructor is `noexcept`. Else it copies them.

### Which function runs?

| Code | Function |
|------|----------|
| `T b = a;` | copy constructor |
| `b = a;` | copy assignment |
| `T b = std::move(a);` | move constructor |
| `T b = T();` or `T b = make();` | none: the object is made directly in `b` |
| `const T k; T b = std::move(k);` | copy constructor: `const T&&` cannot bind to `T&&` |

`std::move` does not move. It is only a cast to `T&&`. The move
constructor does the work, if the overload resolution selects it.

Since C++17, a `return T();` or `T b = T();` makes no temporary. This is
**guaranteed copy elision**. The function needs no copy or move function.

## 5. A named rvalue reference is an lvalue

```cpp
Record(Record&& o) : name(o.name) {}             // copies! o.name is an lvalue
Record(Record&& o) : name(std::move(o.name)) {}  // moves
```

The type of `o` is `Record&&`, but `o` has a name. Each expression with a
name is an lvalue. Thus you must write `std::move` for each member again.

## 6. When the compiler makes the move functions

The compiler makes the move functions only if the class declares none of
these: copy constructor, copy assignment, move functions, destructor.

```cpp
struct Record {
    std::string name;
    ~Record() { log("bye"); }   // now there is no implicit move:
};                              // Record r2 = std::move(r1); copies
```

This copy is silent: the code compiles, but it is slow. e10 shows the
correct fix (`= default`). Here you write the moves by hand.

## 7. Count the calls

You can find which function runs with a small type that prints in each
special member function:

```cpp
struct Trace {
    Trace() { std::puts("default"); }
    Trace(const Trace&) { std::puts("copy-ctor"); }
    Trace(Trace&&) noexcept { std::puts("move-ctor"); }
    Trace& operator=(const Trace&) { std::puts("copy-assign"); return *this; }
    Trace& operator=(Trace&&) noexcept { std::puts("move-assign"); return *this; }
    ~Trace() { std::puts("dtor"); }
};
```

The lab has `kata::Counted` in `lib/kata_counted.hpp`. It counts the calls.

## 8. Summary

| Function | For a class that owns a raw resource |
|----------|--------------------------------------|
| Destructor | Free the resource. |
| Copy constructor | Make a deep copy. |
| Copy assignment | Copy-and-swap: copy, then swap. |
| Move constructor | Take the resource with `std::exchange`. `noexcept`. |
| Move assignment | Free the old resource, then take the new one. Test self-move. `noexcept`. |
| Moved-from object | Valid and empty. |
