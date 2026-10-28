# Python Kata Exercises

A collection of compact, focused Python 3.12+ kata exercises, from first steps to
modern idioms, patterns and systems programming. Same format as `../cpp_kata`:
each kata is one self-contained, runnable file with brief code and verbose
comments. Read the file top to bottom, run it, then change things and re-run.

## Kata List

### 1. Basics (start here, in this order)
- **kata_basics.py** - Variables, built-in types, operators, truthiness, if/for/while, for-else, f-string printing
- **kata_strings.py** - Slicing, string methods, format spec, bytes vs str, textwrap, regular expressions
- **kata_collections.py** - list, tuple, dict, set, deque, Counter, defaultdict, heapq, bisect, copying and aliasing
- **kata_functions.py** - Parameters, defaults, `*args`/`**kwargs`, positional/keyword-only, mutable default pitfall, scope
- **kata_classes.py** - Classes, properties, classmethod/staticmethod, inheritance, `super()`, ABCs, MRO, composition
- **kata_exceptions.py** - try/except/else/finally, custom exceptions, chaining, `add_note`, ExceptionGroup and `except*`
- **kata_modules_packages.py** - Imports, `__name__ == "__main__"`, packages, `__init__.py`, `__all__`, `sys.path`, `python -m`
- **kata_venv_packaging.py** - Virtual environments, pip, activation, `pyproject.toml`, requirements, project layout
- **kata_file_io.py** - pathlib, `open()` modes, line iteration, directories, shutil, JSON and CSV

### 2. Language Features
- **kata_comprehensions.py** - List/set/dict comprehensions, walrus `:=`, unpacking, zip/enumerate
- **kata_lambdas_closures.py** - Lambdas, closures, late binding, `nonlocal`, partial, key functions
- **kata_generators_iterators.py** - Iterator protocol, generators, `yield from`, pipelines, `send()`
- **kata_decorators.py** - Function/class decorators, `functools.wraps`, decorators with arguments, `cache`
- **kata_dunder_methods.py** - Operator overloading, `__eq__`/`__hash__`, container protocol, `__slots__`, `__call__`
- **kata_dataclasses.py** - `@dataclass` (frozen, order, slots, kw_only), Enum/StrEnum/IntFlag, NamedTuple, TypedDict
- **kata_type_hints.py** - Annotations, PEP 695 generics, Protocols (≈ C++ concepts), Literal, overload, TypeGuard
- **kata_context_managers.py** - `with` as RAII, `__enter__`/`__exit__`, `@contextmanager`, ExitStack
- **kata_pattern_matching.py** - `match`/`case`: literal, sequence, mapping and class patterns, guards
- **kata_itertools_functools.py** - Lazy iterator tools, groupby, combinatorics, reduce, singledispatch, cached_property
- **kata_bit_operations.py** - Bitwise operators, bit tricks, fixed-width masks, endianness, `struct`

### 3. Design Patterns
- **kata_factory.py** - Simple factory, factory method, abstract factory, self-registering classes
- **kata_observer.py** - Classic observer with weak references, callback events, event bus
- **kata_visitor.py** - Double dispatch, getattr dispatch, singledispatchmethod, `match` over a union, `ast.NodeVisitor`

### 4. Systems
- **kata_threading.py** - Threads, the GIL, locks, Queue, Event, ThreadPoolExecutor, ProcessPoolExecutor
- **kata_asyncio.py** - Coroutines, gather, TaskGroup, timeouts, cancellation, async Queue, Semaphore
- **kata_sockets.py** - TCP server/client, framing, socketserver
- **kata_http_server.py** - http.server click counter: routing, GET vs POST, Post/Redirect/Get, JSON endpoint, thread-safe state, urllib client
- **kata_linux_os.py** - Running terminal commands (subprocess, pipes, shell=True vs lists, shlex), env/users, stat/chmod/umask, links, atomic replace, fork/exec/pipe, signals, /proc
- **kata_arg_parsing.py** - argparse: options, types, subcommands, mutually exclusive groups

## Running

Requires Python 3.12+ (tested with 3.13). No third-party packages needed.
`kata_linux_os.py` needs Linux; its file exercises run in a temporary directory that is removed afterwards.

```bash
make run NAME=kata_basics       # run one kata
make list                       # list available katas
make check                      # run every kata, report ok/FAIL
make typecheck                  # optional: needs mypy (pip install mypy in a venv)
make clean                      # remove __pycache__ / .mypy_cache
```

Or directly:

```bash
python3 katas/kata_basics.py
python3 -i katas/kata_basics.py   # run, then stay in a REPL to experiment
```

## Socket and CLI Katas

`kata_sockets.py` is self-contained by default (it starts its own server in a
background thread). To use two terminals like the C++ version:

```bash
python3 katas/kata_sockets.py server    # Terminal 1
python3 katas/kata_sockets.py client    # Terminal 2 (or: nc localhost 8080)
```

`kata_http_server.py` also runs a self-contained demo; `python3 katas/kata_http_server.py server`
serves the click counter at http://localhost:8080/ for a real browser.

`kata_arg_parsing.py` runs demo command lines when called without arguments;
pass real arguments to try it yourself, e.g. `python3 katas/kata_arg_parsing.py greet Alice -n 2 --shout`.

## C++ → Python Map

| C++ kata | Python counterpart |
|---|---|
| lambdas | kata_lambdas_closures |
| templates, concepts, sfinae | kata_type_hints (generics, Protocols) |
| move semantics, pointers/smart pointers | kata_collections (aliasing/copying), kata_observer (weakref) |
| raii | kata_context_managers |
| containers, stl_algorithms, ranges | kata_collections, kata_itertools_functools, kata_generators_iterators |
| string_operations, filesystem | kata_strings, kata_file_io |
| crtp | kata_classes (MRO, mixins), kata_factory (`__init_subclass__`) |
| visitor, factory, observer | same names |
| threading, sockets, arg_parsing, bit_operations | same names (+ kata_asyncio) |
