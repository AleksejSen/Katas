# Learn: the rule of zero, three and five

---

## 1. The three rules

- **Rule of zero:** a class that does not manage a resource directly
  declares no special member functions. Its members (`std::string`,
  `std::vector`, `std::unique_ptr`) do the work.
- **Rule of three (C++98):** if a class needs a destructor, a copy
  constructor or a copy assignment, it needs all three.
- **Rule of five (C++11):** if a class declares one of the five (destructor,
  copy constructor, copy assignment, move constructor, move assignment),
  declare all five.

Use the rule of zero for almost all classes. Write the five functions only
in a small class that owns one resource, for example `Buffer` in e09 or
`FileHandle` in e07. Then other classes hold that small class as a member.

## 2. The rule of zero

```cpp
class Person {                 // no special member functions
    std::string name_;
    std::vector<std::string> phones_;
};
```

The compiler versions copy, move and destroy each member. They are correct,
`noexcept` when possible, and they do not forget a member when you add one.

A hand-written copy function is a risk:

```cpp
Person& operator=(const Person& o) {
    name_ = o.name_;           // phones_ is forgotten: a bug
    return *this;
}
```

It also stops the compiler version of the move functions (see section 3).

### A resource with the rule of zero

Put each resource in an owner type, and use that type as a member:

| Resource | Owner type |
|----------|------------|
| Memory for many values | `std::vector<T>` |
| One heap object | `std::unique_ptr<T>` |
| A C handle | `std::unique_ptr<T, Deleter>` |
| Shared ownership | `std::shared_ptr<T>` |

```cpp
struct ConnCloser {
    void operator()(Conn* c) const noexcept { conn_close(c); }
};

class Socket {
    std::unique_ptr<Conn, ConnCloser> c_;   // Socket is move-only now
};
```

## 3. What the compiler makes

| You declare | Copy functions | Move functions |
|-------------|----------------|----------------|
| Nothing | made | made |
| A destructor | made (deprecated) | **not declared** |
| A copy constructor or a copy assignment | the other copy function: made (deprecated) | **not declared** |
| A move constructor or a move assignment | **deleted** | the other move function: not declared |

"Not declared" is different from "deleted":

- A move function that is **not declared** does not take part in overload
  resolution. Thus `X b = std::move(a);` uses the copy constructor. The code
  compiles, but it copies.
- A function that is **deleted** takes part. If overload resolution selects
  it, the code does not compile.

The compiler also deletes a function when a member cannot do it. For
example, a `std::unique_ptr` member deletes the copy functions, and a
`const` member deletes the assignments.

## 4. `= default`

`= default` asks for the compiler version. Use it when you must declare a
function, but the compiler version is correct.

The usual case is a base class:

```cpp
class Shape {
public:
    virtual ~Shape() = default;                 // necessary for delete through a Shape*
    Shape(const Shape&) = default;              // without these four lines,
    Shape& operator=(const Shape&) = default;   // a move of a derived class
    Shape(Shape&&) = default;                   // copies the Shape part
    Shape& operator=(Shape&&) = default;
};
```

A defaulted move function is `noexcept` if the moves of all members are
`noexcept`.

## 5. `= delete`

`= delete` removes a function. A call to it does not compile.

```cpp
class Mutex {
public:
    Mutex(const Mutex&) = delete;
    Mutex& operator=(const Mutex&) = delete;
};
```

The deleted copy constructor is declared. Thus the move functions are not
declared (section 3), and `Mutex` cannot move either. Use this for types
with an identity: a mutex, a thread pool, an object that other objects
point to.

For a move-only type, declare the moves with `= default` too, or use the
rule of zero with a move-only member.

## 6. Make a decision

1. Does the class own a resource directly (a raw pointer, a file
   descriptor, a C handle)?
   - No: use the rule of zero.
   - Yes: can a `std::unique_ptr` with a deleter, or a `std::vector`, own
     it? Then use that member and the rule of zero.
   - Else: write one small owner class with all five functions.
2. Is it a base class with virtual functions? Declare a virtual destructor
   with `= default`, and the four copy and move functions with
   `= default` (or `= delete`).
3. Must the object not be copied? Use `= delete` or a move-only member.

## 7. Summary

| Class | Special member functions |
|-------|--------------------------|
| Data and standard types only | none (rule of zero) |
| Owns a raw resource | all five (rule of five), in a small owner class |
| Base class | `virtual ~X() = default;` and the four others `= default` |
| No copy, no move | copy functions `= delete` |
| Move-only | a `unique_ptr` member, or moves `= default` and copies `= delete` |
