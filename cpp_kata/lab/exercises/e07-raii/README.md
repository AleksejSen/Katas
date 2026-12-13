# RAII: FileHandle, ScopeGuard, unique_ptr with a custom deleter

**Scenario:** A service uses C APIs: `FILE*` from `<cstdio>` and a resource
API in `resource.hpp`. Each error path must close and release everything,
also when an exception occurs. The team rule is: no manual cleanup, and no
`try`/`catch` only for cleanup. Each resource has an owner object.

Work directory: `kata path e7` · Files: `task.hpp` (and `resource.hpp` to read)

All tasks are in `task.hpp`. Do not change the public interface.
Do not change `resource.hpp`.

---

## Tasks

### FileHandle

1. The constructor opens a file with `std::fopen`. If it fails, it throws
   `std::runtime_error`. The destructor closes the file.
2. Make `FileHandle` move-only. Delete the copy operations. Write a
   `noexcept` move constructor and move assignment. A moved-from handle has
   no file. Move assignment closes the old file first. A self-move must not
   break the handle.
3. `write` writes the text and throws if `std::fwrite` writes less.
   `read_file` returns the full text of a file. Use a `FileHandle` in it.

### ScopeGuard

4. `ScopeGuard<F>` calls `f` in its destructor, unless `dismiss()` was
   called. It is move-only. A moved-from guard does not call `f`.

### unique_ptr with a custom deleter

5. Write `ResourceDeleter`. It calls `res_release`. `make_resource` returns
   a `ResourcePtr`, or throws if `res_acquire` returns `nullptr`.
6. `acquire_all` acquires a resource for each id. If one acquire fails, all
   resources are released. Do not use `try`/`catch`.

### Transaction

7. `Transaction` adds values to a vector. If it is destroyed before
   `commit()`, it removes the values that it added (rollback).
8. `add_all` uses a `Transaction`. A negative value throws, and the vector
   does not change. Do not use `try`/`catch`.

The check also has **compile-fail tests**: a copy of a `FileHandle` or a
`ScopeGuard` must not compile.

---

Check your work: `kata check e7`
