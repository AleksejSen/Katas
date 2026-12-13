# Learn: RAII

---

## 1. The idea

RAII means "Resource Acquisition Is Initialization". An object gets the
resource in its constructor. Its destructor releases the resource.

C++ calls the destructor of each local object when the scope ends: at a
`return`, at the end of a block, and when an exception goes through the
scope. Thus the resource is always released.

```cpp
void bad() {
    FILE* f = std::fopen("x.txt", "w");
    if (!step1()) return;         // leak: f is not closed
    step2();                      // leak if step2 throws
    std::fclose(f);
}

void good() {
    FileHandle f("x.txt", "w");   // the destructor closes the file in each case
    if (!step1()) return;
    step2();
}
```

Examples in the standard library: `std::vector` (memory), `std::unique_ptr`,
`std::fstream` (files), `std::lock_guard` (a mutex), `std::jthread` (a thread).

## 2. Write a RAII class

```cpp
class Socket {
public:
    explicit Socket(int port) : fd_(::open_socket(port)) {
        if (fd_ < 0) throw std::runtime_error("open failed");
    }
    ~Socket() { if (fd_ >= 0) ::close_socket(fd_); }

    Socket(const Socket&) = delete;                 // one owner only
    Socket& operator=(const Socket&) = delete;

    Socket(Socket&& o) noexcept : fd_(std::exchange(o.fd_, -1)) {}
    Socket& operator=(Socket&& o) noexcept {
        if (this != &o) {
            if (fd_ >= 0) ::close_socket(fd_);      // release the old resource
            fd_ = std::exchange(o.fd_, -1);         // take the new one
        }
        return *this;
    }
private:
    int fd_ = -1;
};
```

Rules:

- **Copy:** two owners of one handle close it two times. Delete the copy
  operations (or make a real copy of the resource).
- **Move:** the new object takes the resource. The old object gets an
  "empty" value. Its destructor does nothing.
- **`noexcept` move:** `std::vector` moves elements only if the move is
  `noexcept`. Otherwise it copies them (or it cannot compile).
- **The destructor must not throw.** Destructors are `noexcept` by default.
- **A failed constructor:** if the constructor throws, the destructor does
  not run. The members that were constructed are destroyed.

`std::exchange(x, v)` sets `x` to `v` and returns the old value.

## 3. `std::unique_ptr` with a custom deleter

You often do not need your own class. `unique_ptr` takes a deleter:

```cpp
struct FileCloser {
    void operator()(std::FILE* f) const noexcept { std::fclose(f); }
};
using FilePtr = std::unique_ptr<std::FILE, FileCloser>;

FilePtr f(std::fopen("x.txt", "r"));
if (!f) throw std::runtime_error("open failed");
std::fgets(buf, sizeof buf, f.get());
```

`unique_ptr` does not call the deleter for `nullptr`. A deleter type without
state adds no size to the pointer. A function pointer as deleter
(`std::unique_ptr<FILE, int(*)(FILE*)>`) adds 8 bytes.

C++23 has `std::out_ptr` for C functions that return a pointer through a parameter:

```cpp
ResourcePtr p;
c_api_create(std::out_ptr(p));   // c_api_create(Resource** out)
```

## 4. Scope guards

A scope guard runs a function at the end of the scope. Use it for one-time
cleanup that has no class:

```cpp
auto guard = ScopeGuard([&] { std::filesystem::remove(tmp); });
write(tmp);
std::filesystem::rename(tmp, target);
guard.dismiss();   // success: do not remove
```

C++ library extensions (and many libraries) have `scope_exit`,
`scope_fail` and `scope_success`.

## 5. Exception safety

RAII is the base of exception safety. The three levels:

| Guarantee | Meaning |
|-----------|---------|
| No-throw | The function never throws (destructors, `swap`, moves). |
| Strong | If it throws, the state is as before the call ("commit or rollback"). |
| Basic | If it throws, there is no leak and the objects are valid. |

A rollback object gives the strong guarantee without `try`/`catch`:

```cpp
void add_all(std::vector<int>& data, const std::vector<int>& values) {
    Transaction tx(data);      // remembers data.size()
    for (int v : values) tx.push(validate(v));   // validate can throw
    tx.commit();               // only at the end
}                              // no commit: the destructor removes the new values
```

## 6. A vector of owners

```cpp
std::vector<ResourcePtr> all;
for (int id : ids) all.push_back(make_resource(id));   // if one throws ...
return all;                                            // ... all are released
```

The vector owns the pointers. When an exception destroys the vector, each
`unique_ptr` releases its resource. You need no `catch`.

## 7. Cheat sheet

| Need | Use |
|------|-----|
| Heap memory | `std::make_unique`, `std::vector` |
| A C handle with a close function | `std::unique_ptr<T, Deleter>` |
| A handle that is not a pointer (`int fd`) | your own move-only class |
| A mutex | `std::scoped_lock`, `std::unique_lock` |
| One-time cleanup | a scope guard |
| Commit or rollback | a transaction object with `commit()` |
| A moved-from value | `std::exchange(o.member, empty)` |
