# The rule of zero, three and five

**Scenario:** You do a code review of old classes. Some classes have
special member functions that they do not need. One of them has a bug.
Others need special member functions, but they do not have them. Thus a
move is a silent copy, or a copy closes a connection two times. Make each
class correct with the least code.

Work directory: `kata path e10` · Files: `task.hpp`, `answers/q1` .. `answers/q4`
(and `conn.hpp` to read)

Do not change the public interface. Do not change `conn.hpp`. Remove the
`TODO` lines when you do a task.

---

## Tasks

1. **Person:** the starter has a copy constructor, a copy assignment and a
   destructor. Are they necessary? Use the rule of zero. Then a `Person`
   copies all members, and it moves.
2. **Image:** the starter owns its pixels with `new[]` and `delete[]`. It
   has a copy, but no move. Replace the raw pointer with a
   `std::vector<int>`. Then remove all special member functions.
3. **Shape:** a base class needs a virtual destructor. But a declared
   destructor stops the compiler version of the move functions. Make the
   destructor `= default`, and declare the copy and move functions with
   `= default` (the rule of five).
4. **Token:** a `Token` has an identity. It must not be copied or moved.
   Use `= delete`.
5. **Socket:** the starter has a raw `Conn*` and a destructor, but no copy
   functions (the rule of three is broken). Hold the connection in a
   `std::unique_ptr` with a custom deleter that calls `conn_close`. Then
   remove the destructor. `Socket` is move-only with no special member
   functions.

### Questions

6. Write `yes`, `no` or the name of a function (`copy-ctor`, `move-ctor`)
   in each file.

| File | Question |
|------|----------|
| `answers/q1` | A class has a `std::unique_ptr` member and no special member functions. Does `X b = a;` compile? |
| `answers/q2` | A class declares only `~X()`. Which function runs for `X b = std::move(a);`? |
| `answers/q3` | A class declares only `X(X&&)`. Does `X b = a;` compile? |
| `answers/q4` | A class declares only `X(const X&)`. Does `X b = std::move(a);` compile? |

The check also has **compile-fail tests** and **rules**. For example: no
special member functions in `Person`, `Image` and `Socket`.

---

Check your work: `kata check e10`
