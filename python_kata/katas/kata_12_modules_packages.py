# Kata: Modules & Packages - Brief code, verbose comments
#
# A MODULE is one .py file. A PACKAGE is a folder of modules with an
# __init__.py. This kata writes a tiny package into a temp folder and
# imports it, so you can see every file:
#
#   shapes/
#   ├── __init__.py    <- runs on `import shapes`
#   ├── circle.py      <- shapes.circle
#   └── __main__.py    <- runs on `python -m shapes`
#
# Key concepts:
# - import x / from x import y / import x as z
# - from . import y: relative import inside a package
# - __name__ is "__main__" when a file is run directly, else the module name
# - A module's code runs ONCE; later imports reuse the cached module (sys.modules)
# - sys.path lists the folders Python searches for imports
# - importlib.import_module("name") imports by a name in a string
#
# THEORY
#
# What `import x` does
#   1. Look in sys.modules: if x was imported before, reuse it. 2. Find: ask
#   the finders in sys.meta_path to search the folders in sys.path. 3. Load:
#   create a module object and RUN the file top to bottom inside it. 4. Bind
#   the name x in the importing module. A module is an object whose __dict__ is
#   the file's global namespace.
#
# from x import y
#   Still runs all of x, then copies the reference y into your namespace. If x
#   later rebinds x.y, your y keeps the old object. `import x` + x.y always
#   sees the current value.
#
# sys.path and shadowing
#   Entries: the script's folder (or the current directory with -m / -c),
#   PYTHONPATH, the standard library, then site-packages. A local file named
#   random.py or json.py hides the standard module of the same name.
#
# Packages
#   A folder with __init__.py. That file runs when the package or any of its
#   submodules is first imported, and it is where a package chooses its public
#   names (often listed in __all__, which controls `from x import *`). A folder
#   without __init__.py can still be imported as a namespace package (PEP 420).
#
# Relative imports and python -m
#   `from . import y` is resolved from __package__, so it works only inside a
#   package. Running a module inside a package as a plain script breaks it; run
#   it as `python -m package.module` instead.
#
# The main guard
#   The file you run is named "__main__". `if __name__ == "__main__":` lets a
#   file be both an importable module and a script.
#
# Circular imports
#   If a imports b and b imports a, one sees the other half-initialised and
#   names are missing (ImportError / AttributeError). Fix by moving shared code
#   to a third module or importing inside the function that needs it.
#
# Bytecode cache
#   Imported modules are compiled to __pycache__/name.cpython-3XX.pyc and
#   recompiled only when the source changes. The script you run directly isn't
#   cached.

import importlib
import subprocess
import sys
import tempfile
import textwrap
from pathlib import Path

FILES = {
    "shapes/__init__.py": """
        print("  [shapes/__init__.py runs]")
        from .circle import Circle   # Lets users write: from shapes import Circle
    """,
    "shapes/circle.py": """
        import math

        class Circle:
            def __init__(self, r):
                self.r = r

            def area(self):
                return math.pi * self.r ** 2
    """,
    "shapes/__main__.py": """
        from shapes import Circle
        print(f"python -m shapes: area = {Circle(2).area():.2f}")
    """,
}

print("=== Modules & Packages Kata ===\n")
print(f"this file's __name__: {__name__!r}")

import json                  # noqa: E402 (imports are normally at the top)
from math import sqrt        # noqa: E402
import collections as col    # noqa: E402
print(f"json.dumps: {json.dumps({'a': 1})}, sqrt(2)={sqrt(2):.3f}, col.Counter('aab')={col.Counter('aab')}\n")

with tempfile.TemporaryDirectory() as tmp:
    root = Path(tmp)
    for rel, src in FILES.items():
        (root / rel).parent.mkdir(exist_ok=True)
        (root / rel).write_text(textwrap.dedent(src))

    sys.path.insert(0, str(root))  # Make the folder importable (real projects: pip install -e .)

    print("first import:")
    import shapes  # type: ignore[import-not-found]
    print("second import (cached, nothing runs):")
    import shapes as again  # type: ignore[import-not-found]
    print(f"  same object: {shapes is again}, in sys.modules: {'shapes' in sys.modules}")
    print(f"  Circle(1).area() = {shapes.Circle(1).area():.2f}")

    mod = importlib.import_module("shapes.circle")  # Name known only at runtime
    print(f"\nimportlib -> {mod.__name__}")

    out = subprocess.run([sys.executable, "-m", "shapes"], cwd=root, capture_output=True, text=True)
    print(out.stdout.strip().splitlines()[-1])
