# Python Kata Exercises

A collection of compact, focused Python 3.12+ kata exercises, from first steps to
modern idioms, patterns and systems programming. Same format as `../cpp_kata`:
each kata is one self-contained, runnable file with brief code and verbose
comments. Read the file top to bottom, run it, then change things and re-run.

## Kata List

Numbered in learning order: work through them from 01 upwards.

### Basics
- **kata_01_basics.py** - Variables, types, operators, truthiness, if/for/while, f-strings
- **kata_02_strings.py** - Slicing, string methods, format spec, bytes vs str, regex
- **kata_03_collections.py** - list, tuple, dict, set, deque, Counter, defaultdict, aliasing vs copying
- **kata_04_functions.py** - Defaults, keyword args, `*args`/`**kwargs`, mutable default pitfall, scope
- **kata_05_comprehensions.py** - List/set/dict comprehensions, generator expressions, unpacking, zip/enumerate
- **kata_06_lambdas_closures.py** - Lambdas, `key=`, closures, `nonlocal`, late binding
- **kata_07_exceptions.py** - try/except/else/finally, custom exceptions, `raise ... from`
- **kata_08_file_io.py** - pathlib, `open()` modes, directories, JSON and CSV

### Classes and Projects
- **kata_09_classes.py** - `__init__`, properties, classmethod/staticmethod, inheritance, ABCs
- **kata_10_dunder_methods.py** - Operators, `__eq__`/`__hash__`, ordering, container protocol, `__call__`
- **kata_11_dataclasses.py** - `@dataclass` (defaults, frozen, order), Enum, IntFlag
- **kata_12_modules_packages.py** - Imports, packages, `__name__`, `sys.modules`, `sys.path`, `python -m`
- **kata_13_venv_packaging.py** - Virtual environments, pip, `pyproject.toml`

### Language Features
- **kata_14_generators_iterators.py** - Iterator protocol, generators, `yield from`, lazy pipelines
- **kata_15_decorators.py** - Decorators, `functools.wraps`, decorators with arguments, stacking, `cache`
- **kata_16_context_managers.py** - `with`, `__enter__`/`__exit__`, `@contextmanager`, `suppress`
- **kata_17_pattern_matching.py** - `match`/`case`: literal, sequence, mapping and class patterns, guards
- **kata_18_type_hints.py** - Annotations, generics, Protocols, Literal
- **kata_19_itertools_functools.py** - itertools building blocks, groupby, combinatorics, reduce, partial
- **kata_20_bit_operations.py** - Bitwise operators, single-bit tricks, masks, endianness, `struct`

### Design Patterns
- **kata_21_factory.py** - Simple factory, decorator registry, factory method, alternative constructors
- **kata_22_observer.py** - Callback events, unsubscribe, event bus
- **kata_23_visitor.py** - getattr dispatch, `match`-based visitor, `ast.NodeVisitor`

### Systems
- **kata_24_arg_parsing.py** - argparse: positionals, options, types, flags, subcommands
- **kata_25_linux_os.py** - subprocess, shell vs list, env, permissions, links, atomic replace, fork, signals
- **kata_26_threading.py** - Threads, the GIL, locks, Queue, ThreadPoolExecutor, ProcessPoolExecutor
- **kata_27_asyncio.py** - Coroutines, gather, TaskGroup, timeouts, async Queue, `to_thread`
- **kata_28_sockets.py** - TCP echo server/client, line framing
- **kata_29_http_server.py** - http.server click counter: routing, GET vs POST, redirect, lock, urllib client
- **kata_30_gui_tkinter.py** - tkinter controls tour: Entry, Button, Checkbutton, Radiobutton, Combobox, Scale, Spinbox, Listbox, Text, messagebox
- **kata_31_tui_curses.py** - curses todo list: wrapper, windows, colors, keys, timeout, resize, line editor, pty-driven demo

## Running

Requires Python 3.12+ (tested with 3.13). No third-party packages needed.
`kata_25_linux_os.py` needs Linux; its file exercises run in a temporary directory that is removed afterwards.

```bash
make run NAME=kata_01_basics    # run one kata
make run NAME=kata_31_tui_curses ARGS=tui   # pass arguments to a kata
make list                       # list available katas
make check                      # run every kata, report ok/FAIL
make typecheck                  # optional: needs mypy (pip install mypy in a venv)
make clean                      # remove __pycache__ / .mypy_cache
```

Or directly:

```bash
python3 katas/kata_01_basics.py
python3 -i katas/kata_01_basics.py   # run, then stay in a REPL to experiment
```

## Socket, CLI, GUI and TUI Katas

`kata_28_sockets.py` is self-contained by default (it starts its own server in a
background thread). To use two terminals like the C++ version:

```bash
python3 katas/kata_28_sockets.py server    # Terminal 1
python3 katas/kata_28_sockets.py client    # Terminal 2 (or: nc localhost 8080)
```

`kata_29_http_server.py` also runs a self-contained demo; `python3 katas/kata_29_http_server.py server`
serves the click counter at http://localhost:8080/ for a real browser.

`kata_30_gui_tkinter.py` opens a window, drives it from code, prints what happened and
closes it after a moment. To use it yourself:
`python3 katas/kata_30_gui_tkinter.py gui`. Needs Tk: `sudo apt install python3-tk` if `import tkinter` fails.

`kata_31_tui_curses.py` runs the app in a pseudo-terminal, types keys into it and prints the
final screen. To use it yourself: `python3 katas/kata_31_tui_curses.py tui`. Needs Linux/macOS.

`kata_24_arg_parsing.py` runs demo command lines when called without arguments;
pass real arguments to try it yourself, e.g. `python3 katas/kata_24_arg_parsing.py greet Alice -n 2 --shout`.

## C++ → Python Map

| C++ kata | Python counterpart |
|---|---|
| lambdas | kata_06_lambdas_closures |
| templates, concepts, sfinae | kata_18_type_hints (generics, Protocols) |
| move semantics, pointers/smart pointers | kata_03_collections (aliasing/copying) |
| raii | kata_16_context_managers |
| containers, stl_algorithms, ranges | kata_03_collections, kata_19_itertools_functools, kata_14_generators_iterators |
| string_operations, filesystem | kata_02_strings, kata_08_file_io |
| crtp | kata_09_classes, kata_21_factory |
| visitor, factory, observer | same names |
| threading, sockets, arg_parsing, bit_operations | same names (+ kata_27_asyncio) |
