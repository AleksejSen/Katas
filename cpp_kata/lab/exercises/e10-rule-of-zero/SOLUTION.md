# Solution: the rule of zero, three and five

The full file is in `exercises/e10-rule-of-zero/solution/task.hpp`.

## Task 1: Person

Remove the copy constructor, the copy assignment and the destructor. The
starter copy assignment did not copy `email_`. Also, because of the
declared copy functions, the compiler did not make the move functions.
Thus `Person b(std::move(a))` copied.

## Task 2: Image

```cpp
class Image {
public:
    Image(int w, int h) : w_(w), h_(h), pixels_(static_cast<std::size_t>(w * h)) {}
    ...
    const int* data() const { return pixels_.data(); }

private:
    int w_;
    int h_;
    std::vector<int> pixels_;
};
```

The vector copies, moves and frees the pixels. A move of an `Image` takes
the memory of the vector. Thus `data()` is the same pointer after the move.

## Task 3: Shape

```cpp
virtual ~Shape() = default;
Shape(const Shape&) = default;
Shape& operator=(const Shape&) = default;
Shape(Shape&&) = default;
Shape& operator=(Shape&&) = default;
```

`Circle` uses the rule of zero. Its compiler versions call the functions
of `Shape`. Without the defaulted moves in `Shape`, a move of a `Circle`
copied the `Shape` part.

## Task 4: Token

```cpp
Token(const Token&) = delete;
Token& operator=(const Token&) = delete;
```

You do not need to delete the move functions. They are not declared, so a
move selects the deleted copy constructor.

## Task 5: Socket

```cpp
struct ConnCloser {
    void operator()(Conn* c) const noexcept { conn_close(c); }
};

class Socket {
public:
    explicit Socket(int port) : c_(conn_open(port)) {}
    int port() const { return c_->port; }
    bool is_open() const { return c_ != nullptr; }
private:
    std::unique_ptr<Conn, ConnCloser> c_;
};
```

The starter copied the raw pointer. When the vector grew, it copied each
`Socket` and destroyed the old one. Thus it closed the connections too
early, and then two times.

## Task 6: answers

| File | Answer | Why |
|------|--------|-----|
| q1 | `no` | The copy constructor of `std::unique_ptr` is deleted. Thus the compiler deletes the copy constructor of `X`. |
| q2 | `copy-ctor` | A declared destructor stops the move functions. The move falls back to the copy. |
| q3 | `no` | A declared move constructor deletes the copy constructor. |
| q4 | `yes` | The move constructor is not declared. `const X&` binds to an rvalue, so the copy constructor runs. |
