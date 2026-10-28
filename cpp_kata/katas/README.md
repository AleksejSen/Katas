# Modern C++ Kata Exercises

A collection of compact, focused C++23 kata exercises demonstrating modern C++ concepts and patterns.

## Kata List

### Language & Generic Programming
- **kata_templates.cpp** - Templates: specialization, NTTPs, CTAD, variadic templates, fold expressions, perfect forwarding, index_sequence, type lists, type traits, deducing this
- **kata_concepts.cpp** - C++20 concepts and compile-time polymorphism
- **kata_sfinae.cpp** - The pre-concepts way: SFINAE, `std::enable_if`, `void_t` detection, hand-written range adaptors
- **kata_lambdas.cpp** - Lambda expressions: captures, generic lambdas, constraints
- **kata_move_semantics.cpp** - Move constructors, move assignment, std::optional
- **kata_bit_operations.cpp** - Bitwise operators, `std::bitset`, `<bit>` utilities, `std::byteswap`

### Memory & Resources
- **kata_pointers_smart_pointers.cpp** - Smart pointers, custom deleters, aliasing, `std::out_ptr`
- **kata_raii.cpp** - Resource Acquisition Is Initialization, scope guards, exception safety

### Standard Library
- **kata_containers.cpp** - Sequence, associative and unordered containers and their trade-offs
- **kata_stl_algorithms.cpp** - STL algorithms with std::ranges and C++23 features
- **kata_ranges.cpp** - std::ranges and views, C++23 range adaptors
- **kata_string_operations.cpp** - std::string_view, ranges-based string processing
- **kata_filesystem.cpp** - File operations using std::filesystem

### Design Patterns
- **kata_crtp.cpp** - Curiously Recurring Template Pattern with C++20 concepts
- **kata_visitor.cpp** - Visitor pattern with std::variant and functional approaches
- **kata_factory.cpp** - Simple factory, factory method, abstract factory, registry
- **kata_observer.cpp** - Observer pattern with weak_ptr observers and callback-based events

### Systems
- **kata_threading.cpp** - std::thread, atomics, thread-safe queue, async/future, atomic wait/notify
- **kata_sockets.cpp** - Basic TCP socket programming (Linux)
- **kata_arg_parsing.cpp** - Command-line argument parsing with CLI11

## Building

Requires CMake 3.24+ and a C++23 compiler (tested with g++ 14). CLI11 is used
from the system if installed, otherwise fetched automatically.

### Using root Makefile

```bash
make build                          # configure + build all katas
make run NAME=kata_templates        # build (if needed) and run one kata
make list                           # list available katas
make clean                          # remove build directory
```

### Using CMake directly

```bash
cmake -S katas -B katas/build
cmake --build katas/build -j
./katas/build/kata_templates
```

Every `katas/kata_*.cpp` file is picked up automatically as its own executable.

### Manual compilation

Most katas are single self-contained files:

```bash
g++ -std=c++23 kata_templates.cpp -o kata_templates
g++ -std=c++23 -pthread kata_threading.cpp -o kata_threading
```

`kata_arg_parsing.cpp` needs CLI11 on the include path (e.g. `-I build/_deps/cli11-src/include` after a CMake build).

## Editor Support

The CMake build exports `compile_commands.json`, and `.clangd` points clangd at
`katas/build`, so run `make build` once to get accurate diagnostics.

## Socket Kata Special Instructions

For the socket kata, you need to run two instances:

1. Terminal 1: Run server mode
```bash
./kata_sockets
# Choose option 1 (Server)
```

2. Terminal 2: Run client mode
```bash
./kata_sockets
# Choose option 2 (Client)
```

## Concepts Covered

- **Latest C++ Features**: C++23, C++20 concepts, std::ranges, std::views, std::variant, deducing this
- **Modern C++**: std::filesystem, std::string_view, std::optional, std::format
- **Memory Management**: RAII, smart pointers (unique_ptr, shared_ptr, weak_ptr), custom deleters
- **Design Patterns**: CRTP, Visitor, Factory, Observer with modern implementations
- **Advanced C++**: Move semantics, lambdas with constraints, STL algorithms with ranges
- **Systems Programming**: File I/O, socket programming
- **Concurrency**: Threading, mutexes, atomics, thread-safe queue, async/future, C++20 atomic wait/notify
- **Generic Programming**: Templates, variadic templates, type traits, concepts, SFINAE
- **Functional Programming**: Ranges, views, functional-style algorithms, std::variant

Each kata is designed to be compact and focused, demonstrating the core concept without excessive complexity while showcasing the latest C++23 capabilities.
