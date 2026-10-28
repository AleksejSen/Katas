# Kata: Modules & Packages - Brief code, verbose comments
#
# REQUIREMENTS:
# - Python 3.10+
# - No external dependencies
#
# IMPORTS:
# - importlib: import by name at runtime, reload
# - sys: sys.path (where imports are searched), sys.modules (import cache)
# - tempfile / pathlib / textwrap: build a throwaway package on disk
#
# A MODULE is a single .py file. A PACKAGE is a directory of modules with an
# __init__.py. Importing runs the module's top-level code ONCE and caches the
# resulting module object in sys.modules. This is Python's answer to C++
# headers + translation units + namespaces, all in one.
#
# This kata writes a small package into a temp directory, then imports it,
# so you can see every file involved. The layout it creates:
#
#   shapes/
#   ├── __init__.py        <- runs on `import shapes`, defines the public API
#   ├── circle.py          <- shapes.circle
#   ├── _helpers.py        <- leading underscore: private by convention
#   └── __main__.py        <- runs on `python -m shapes`
#
# Key concepts:
# - import x, from x import y, import x as z, relative imports (from . import)
# - __name__ == "__main__": code that runs only when executed directly
# - __init__.py and __all__: controlling a package's public API
# - sys.path: how Python finds modules (script dir, PYTHONPATH, site-packages)
# - sys.modules: modules are imported once and cached
# - importlib: dynamic imports (plugins)
# - python -m package: running a package as a program

import importlib
import subprocess
import sys
import tempfile
import textwrap
from pathlib import Path

FILES = {
    "shapes/__init__.py": '''
        """Shapes package. Code here runs once, on first import."""
        print("  [shapes/__init__.py executed]")

        # Relative import: '.' is this package. Re-exporting gives callers a
        # flat API: `from shapes import Circle` instead of shapes.circle.Circle
        from .circle import Circle
        from ._helpers import clamp

        __all__ = ["Circle"]          # What `from shapes import *` exports
        __version__ = "1.0.0"
    ''',
    "shapes/circle.py": '''
        import math                   # Absolute import of a stdlib module
        from ._helpers import clamp   # Relative import of a sibling module

        class Circle:
            def __init__(self, r):
                self.r = clamp(r, 0, 100)

            def area(self):
                return math.pi * self.r ** 2

        if __name__ == "__main__":
            # Only when run as: python -m shapes.circle
            print("circle module run directly")
    ''',
    "shapes/_helpers.py": '''
        def clamp(value, lo, hi):
            return max(lo, min(value, hi))
    ''',
    "shapes/__main__.py": '''
        # Runs for: python -m shapes
        from shapes import Circle
        print(f"__main__: Circle(2).area() = {Circle(2).area():.2f}")
    ''',
}


def main() -> None:
    print("=== Modules & Packages Kata ===\n")

    # === __name__ ===
    # When a file is run directly, its __name__ is "__main__".
    # When imported, __name__ is the module's dotted name.
    print(f"This file's __name__: {__name__!r}")
    print(f"This file's __file__: {Path(__file__).name}\n")

    # === Import styles (using the standard library) ===
    import json  # Bind the module name
    from math import pi, sqrt  # Bind specific names
    import collections.abc as cabc  # Alias

    print(f"json.dumps: {json.dumps({'a': 1})}, sqrt(2)={sqrt(2):.3f}, pi={pi:.3f}")
    print(f"alias: {cabc.Sequence}\n")
    # Avoid `from module import *` - it hides where names come from.

    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        for rel, src in FILES.items():
            path = root / rel
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(textwrap.dedent(src).lstrip())
        print(f"Created package in {root}:")
        for p in sorted(root.rglob("*.py")):
            print(f"  {p.relative_to(root)}")
        print()

        # === sys.path ===
        # Imports search these directories in order. The script's own
        # directory is first. Installed packages live in site-packages.
        # Mutating sys.path is fine for a demo; real projects should install
        # the package (pip install -e .) instead - see kata_venv_packaging.
        sys.path.insert(0, str(root))
        print(f"sys.path[0] = {sys.path[0]}  (+{len(sys.path) - 1} more)\n")

        # === Importing the package ===
        print("First import:")
        import shapes  # type: ignore[import-not-found]

        print("Second import (cached, __init__ does NOT run again):")
        import shapes as shapes_again  # type: ignore[import-not-found]  # noqa: F401

        print(f"  same object: {shapes is shapes_again}")
        print(f"  in sys.modules: {'shapes' in sys.modules}, 'shapes.circle' too: {'shapes.circle' in sys.modules}")
        print(f"  version: {shapes.__version__}, __all__: {shapes.__all__}")
        c = shapes.Circle(500)
        print(f"  Circle(500) clamped r={c.r}, area={c.area():.1f}")
        print(f"  module file: {Path(shapes.circle.__file__).relative_to(root)}\n")

        # === Dynamic import ===
        # Import a module whose name is only known at runtime (plugin systems).
        name = "shapes.circle"
        mod = importlib.import_module(name)
        print(f"importlib.import_module({name!r}) -> {mod.__name__}")
        # importlib.reload(mod) re-executes a module (handy in the REPL)
        print()

        # === python -m ===
        # -m runs a module/package as a script, with proper package context so
        # relative imports work. For a package it runs __main__.py.
        out = subprocess.run([sys.executable, "-m", "shapes"], cwd=root, capture_output=True, text=True)
        print(f"$ python -m shapes\n{textwrap.indent(out.stdout, '  ')}")

        sys.path.remove(str(root))

    # === Useful stdlib discovery ===
    # dir(module) lists names, help(module) shows docs. In a shell:
    #   python -m pydoc json        python -c "import json; print(json.__file__)"
    print(f"dir(json) public names: {[n for n in dir(json) if not n.startswith('_')]}")


if __name__ == "__main__":
    main()
