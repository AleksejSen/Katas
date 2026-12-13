# Learn: values, references, pointers and const

---

## 1. Value, reference, pointer

```cpp
int a = 5;
int b = a;        // value: b is a new object, a copy of a
int& r = a;       // reference: r is a second name for a
int* p = &a;      // pointer: p holds the address of a

b = 1;            // a is still 5
r = 2;            // a is now 2
*p = 3;           // a is now 3
```

| | Reference `T&` | Pointer `T*` |
|---|---|---|
| Can be "nothing" | No | Yes, `nullptr` |
| Can refer to a different object later | No | Yes |
| Syntax for use | like the object: `r.size()` | `*p`, `p->size()` |
| Usual use | parameters, return of an element | "maybe an object", optional links, C APIs |

A reference must be initialized. It always refers to the same object.

## 2. How to pass parameters

| You want to | Parameter | Example |
|-------------|-----------|---------|
| Read a cheap type (`int`, `double`, pointer, `string_view`, `span`) | by value: `T` | `int square(int x)` |
| Read an expensive type (`std::string`, `std::vector`, a class) | `const T&` | `size_t count(const Doc& d)` |
| Change the caller's object | `T&` | `void append(Doc& d, ...)` |
| Keep a copy (store it in a member or container) | by value `T`, then `std::move` | `void add(Doc d)` |
| Take the object only if it is a temporary | `T&&` | `void take(Doc&& d)` |
| Read text, and the caller can have `std::string` or `"literal"` | `std::string_view` | `int parse(std::string_view s)` |

"Cheap" means approximately 2 or 3 machine words or less, and no heap memory.

A parameter by value is a **new object**. The function changes only this
copy:

```cpp
void reset(int x) { x = 0; }    // the caller's variable does not change
void reset(int& x) { x = 0; }   // the caller's variable changes
```

## 3. const

```cpp
const int limit = 10;           // you cannot change limit
const Doc& d = doc;             // you cannot change doc through d
```

**const member functions.** A member function that does not change the
object must be `const`. Only `const` member functions can be called on a
`const` object or through a `const&`:

```cpp
class Counter {
public:
    int value() const { return total_; }   // promise: no change
    void add(int n) { total_ += n; }       // changes the object
private:
    int total_ = 0;
};

void show(const Counter& c) {
    c.value();   // OK
    c.add(1);    // error: add is not const
}
```

**Pointers and const.** Read from right to left:

```cpp
const int* p;        // pointer to const int: *p cannot change, p can
int* const p;        // const pointer to int: p cannot change, *p can
const int* const p;  // nothing can change
```

## 4. The range-for loop and auto

```cpp
for (auto x : v)         // x is a COPY of each element
for (auto& x : v)        // x is a reference: you can change the element
for (const auto& x : v)  // x is a const reference: read without a copy
```

`auto` drops references and top-level `const`. Thus `auto x = expr;` is
always a copy. Write `auto&` or `const auto&` if you want a reference.

**Structured bindings** split a pair, a tuple or a struct:

```cpp
auto [lo, hi] = std::pair{1, 9};
for (const auto& [name, age] : ages_map) { ... }   // read
for (auto& [name, age] : ages_map) age += 1;       // change the map
for (auto [name, age] : ages_map) age += 1;        // changes a copy only!
```

## 5. Return values

Return **by value** in most cases. The compiler does not copy the returned
object. It builds the object directly in the caller (copy elision, "RVO").

```cpp
std::vector<int> make() {
    std::vector<int> v(1000);
    return v;               // no copy. Do not write return std::move(v);
}
```

Return a **reference** only when the object lives longer than the function:
a member of `*this`, an element of a parameter, a global.

```cpp
int& max_ref(std::vector<int>& v) { ... return v[i]; }   // OK: v lives in the caller
max_ref(v) = 0;                                          // changes v

int& bad() { int x = 1; return x; }                      // dangling: x is destroyed
```

Return a **pointer** when the result can be "nothing":

```cpp
const Doc* find_doc(const std::vector<Doc>& docs, std::string_view w) {
    for (const auto& d : docs)
        if (d.text.find(w) != std::string::npos) return &d;
    return nullptr;
}

if (const Doc* d = find_doc(docs, "apple")) { use(*d); }
```

(`std::optional<T>` is another way to return "maybe a value". More in e10.)

## 6. Lifetime and dangling views

A `std::string_view` and a `std::span` do not own their data. They only point
to it. If the data is destroyed, the view is dangling.

```cpp
std::string_view ext(std::string path) {      // path is a local copy
    return std::string_view(path).substr(...);  // points into path
}                                             // path is destroyed here -> dangling

std::string_view ext(std::string_view path) { // points into the caller's string
    return path.substr(...);                  // OK, while the caller's string lives
}
```

Also dangerous:

```cpp
std::string_view sv = std::string("temp");    // the temporary string dies at the ;
const auto& first = v[0]; v.push_back(1);     // push_back can move the elements
```

Short strings are often stored inside the `std::string` object (the "small
string optimization"), not on the heap. Thus a dangling view to a short
string sometimes seems to work. ASan finds the problem with long strings.

## 7. lvalues, rvalues and std::move

- An **lvalue** has a name and an address: `d`, `v[0]`, `*p`.
- An **rvalue** is a temporary: `Doc{"x"}`, `a + b`, the return value of
  `make()`.

An rvalue reference `T&&` binds only to rvalues. You can use this to make
two overloads:

```cpp
std::string kind(const Doc&) { return "lvalue"; }   // named objects
std::string kind(Doc&&)      { return "rvalue"; }   // temporaries

Doc d;
kind(d);              // lvalue
kind(Doc{});          // rvalue
kind(std::move(d));   // rvalue
```

`std::move(x)` does not move anything. It is only a cast to `T&&`. It tells
the compiler: "I do not need the value of x any more. You can take its
resources." After a move, `x` is valid, but its value is not specified.
Assign a new value to it or destroy it.

A **move** takes the internal resources (for example the heap buffer of a
`std::string`), so it is cheap. A **copy** duplicates them. (More about
move constructors in e09.)

## 8. Sink parameters

A function that keeps the object takes it by value and moves it:

```cpp
class Library {
public:
    void add(Doc d) { docs_.push_back(std::move(d)); }
private:
    std::vector<Doc> docs_;
};

lib.add(Doc{"x"});   // 0 copies: the temporary goes directly into d, then 1 move
lib.add(doc);        // 1 copy (into d), then 1 move
```

To give a member to the caller and leave the member empty, use
`std::exchange` from `<utility>`:

```cpp
std::vector<Doc> take_all() { return std::exchange(docs_, {}); }
// same as:  auto out = std::move(docs_); docs_.clear(); return out;
```

## 9. Summary

| Bug | Fix |
|-----|-----|
| A function changes a copy | Parameter `T&` |
| A function copies a large object to read it | Parameter `const T&` |
| `for (auto x : big_objects)` | `for (const auto& x : ...)` |
| `push_back(param)` of a sink parameter | `push_back(std::move(param))` |
| A view into a local object | Take a view as the parameter, or return a `std::string` |
| A getter on a `const` object fails | Make it a `const` member function |
