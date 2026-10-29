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
