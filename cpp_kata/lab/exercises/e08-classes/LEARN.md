# Learn: classes

---

## 1. A class keeps an invariant

An invariant is a rule that is always true for an object. For example: "a
temperature is not below -273.15" or "lo <= hi". The constructor makes the
rule true. The member functions keep it true. Thus the data is private.

```cpp
class Account {
public:
    explicit Account(long cents) : cents_(cents) {
        if (cents < 0) throw std::invalid_argument("negative balance");
    }
    long cents() const { return cents_; }
private:
    long cents_;
};
```

`struct` and `class` are almost the same. The members of a `struct` are
public by default. Use `struct` for plain data without an invariant.

## 2. The member initializer list

The list after the `:` constructs the members. The body runs after that.

```cpp
Point(double x, double y) : x_(x), y_(y) {}       // construct
Point(double x, double y) { x_ = x; y_ = y; }     // construct, then assign
```

Use the list. It is necessary for these members:

- `const` members and reference members. You cannot assign them.
- Members without a default constructor.

The members are constructed in the order of their **declaration** in the
class, not in the order of the list. `-Wall` warns if the two orders are
different (`-Wreorder`).

## 3. Default member initializers

```cpp
class Settings {
public:
    Settings() = default;                       // uses the defaults below
    explicit Settings(int interval) : interval_(interval) {}
private:
    int interval_ = 60;
    std::string unit_ = "C";
};
```

If the list sets a member, the list wins. Else the default is used. Thus
each constructor sets only the members that it changes.

## 4. Delegating constructors

A constructor can call a different constructor of the same class. Then the
list has only that call.

```cpp
Range(double lo, double hi) : lo_(lo), hi_(hi) { /* test lo <= hi */ }
explicit Range(double hi) : Range(0.0, hi) {}
```

The test of the invariant is in one place only.

## 5. `explicit`

A constructor with one parameter is also a conversion. Without `explicit`,
the compiler converts silently:

```cpp
void set_target(Celsius t);
set_target(98.6);      // without explicit: compiles. Fahrenheit, by mistake?
set_target(Celsius(37.0));   // with explicit: the caller must write the type
```

Make each one-parameter constructor `explicit`. Leave it out only when the
conversion is natural and has no loss, for example `std::string` from
`const char*`.

## 6. `const` member functions

A `const` after the parameter list means: "this function does not change
the object". You can call only `const` functions on a `const` object or
through a `const&`.

```cpp
double value() const { return v_; }   // callable on a const Celsius
void set(double v) { v_ = v; }        // not callable on a const Celsius
```

Make each function that only reads `const`.

Return a `const&` to a member when a copy is expensive, for example
`const std::string& name() const`. The caller can read the string, but it
cannot change it.

## 7. `mutable`

Sometimes a `const` function must change an internal value that the caller
cannot see: a cache, a counter, or a mutex. Mark that member `mutable`.

```cpp
class Report {
public:
    const std::string& text() const {
        if (!cached_) { text_ = build(); cached_ = true; }
        return text_;
    }
private:
    mutable std::string text_;
    mutable bool cached_ = false;
};
```

Use `mutable` only for values that do not change the visible state.

## 8. `const` data members

```cpp
class Sensor {
    const std::string name_;
};
```

A `const` member does not change after the constructor. But the class is
then not assignable: `a = b` does not compile. Use a `const` member only for
objects that you never assign. Else use a private non-const member with a
getter only.

## 9. `static` members

A `static` data member is one value for the class, not one for each object.
A `static` member function has no `this`. It can use only static members.

```cpp
class Connection {
public:
    Connection() { ++open_; }
    ~Connection() { --open_; }
    static int open() { return open_; }
private:
    static inline int open_ = 0;   // C++17: define it in the class
};

int n = Connection::open();
```

Without `inline`, you must define the member in one `.cpp` file:
`int Connection::open_ = 0;`.

A static member function is also a good **named constructor**:
`Celsius::from_fahrenheit(212.0)`. The name tells the unit.

## 10. Summary

| Item | Rule |
|------|------|
| Invariant | The constructor makes it true. Private data keeps it true. |
| Member initializer list | Use it. It is necessary for `const` and reference members. |
| Default member initializers | Put the defaults in the declaration. |
| Delegating constructor | Test the invariant in one constructor. |
| `explicit` | Use it for each one-parameter constructor. |
| `const` function | Use it for each function that only reads. |
| `mutable` | Only for a cache, a counter or a mutex. |
| `static` | One value for the class. Static functions have no `this`. |
