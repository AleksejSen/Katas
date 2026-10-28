# Kata: Virtual Environments & Packaging - Brief code, verbose comments
#
# REQUIREMENTS:
# - Python 3.11+ (tomllib)
# - Linux/macOS paths (bin/); on Windows the venv uses Scripts\ instead
# - No network access needed (pip is not installed into the demo venv)
#
# IMPORTS:
# - venv: create virtual environments programmatically
# - subprocess / sys: run the venv's interpreter
# - tomllib: parse pyproject.toml
# - importlib.metadata: query installed packages
#
# A virtual environment is an isolated directory with its own interpreter
# link and its own site-packages. Every project should have one, so that
# project A's dependencies never break project B (or your OS's Python -
# Debian even blocks `pip install` system-wide: "externally-managed-environment").
#
# Everyday commands (run these in a shell, not in Python):
#
#   python3 -m venv .venv                 # create (once per project)
#   source .venv/bin/activate             # activate: puts .venv/bin first in PATH
#   python -m pip install requests        # install into the venv
#   python -m pip install -r requirements.txt
#   python -m pip freeze > requirements.txt   # pin exact versions
#   python -m pip install -e .            # install YOUR project in editable mode
#   deactivate                            # leave the venv
#
# Without activating, call the venv's tools by path: .venv/bin/python, .venv/bin/pip
# Add .venv/ to .gitignore - environments are rebuilt, never committed.
#
# Modern alternatives: `uv` (very fast pip+venv replacement: uv venv, uv add,
# uv run), pipx for installing CLI tools globally in their own venvs.
#
# Key concepts:
# - sys.prefix vs sys.base_prefix tells you if you're inside a venv
# - A venv = pyvenv.cfg + bin/python symlink + lib/pythonX.Y/site-packages
# - Activation is just PATH manipulation; it's optional
# - requirements.txt (pinned app deps) vs pyproject.toml (project metadata)
# - Editable installs and console-script entry points

import importlib.metadata
import subprocess
import sys
import tempfile
import tomllib
import venv
from pathlib import Path

PYPROJECT = """\
# pyproject.toml - the single standard config file for a Python project
[project]
name = "mytool"
version = "0.1.0"
requires-python = ">=3.11"
dependencies = [
    "requests>=2.31",        # Ranges for libraries; pin exact versions in apps
]

[project.optional-dependencies]
dev = ["pytest", "mypy"]     # pip install -e ".[dev]"

[project.scripts]
mytool = "mytool.cli:main"   # Creates a `mytool` command on install

[build-system]
requires = ["setuptools>=68"]
build-backend = "setuptools.build_meta"
"""


def in_venv() -> bool:
    # Inside a venv, sys.prefix points at the venv; base_prefix at the real install
    return sys.prefix != sys.base_prefix


def main() -> None:
    print("=== Virtual Environments & Packaging Kata ===\n")

    # === Where am I running? ===
    print(f"Interpreter:  {sys.executable}")
    print(f"Version:      {sys.version.split()[0]}")
    print(f"sys.prefix:   {sys.prefix}")
    print(f"base_prefix:  {sys.base_prefix}")
    print(f"Inside venv?  {in_venv()}\n")

    with tempfile.TemporaryDirectory() as tmp:
        env_dir = Path(tmp) / ".venv"

        # === Create a venv ===
        # Equivalent to: python3 -m venv .venv --without-pip
        # (with_pip=True would bootstrap pip via ensurepip; skipped for speed)
        venv.create(env_dir, with_pip=False)
        print(f"Created venv at {env_dir}")
        for p in sorted(env_dir.iterdir()):
            print(f"  {p.name}/" if p.is_dir() else f"  {p.name}")
        print(f"\npyvenv.cfg:\n{(env_dir / 'pyvenv.cfg').read_text()}")

        # === Use the venv's interpreter ===
        # No activation needed: just run its python by path.
        env_python = env_dir / "bin" / "python"
        code = "import sys; print(sys.prefix != sys.base_prefix, sys.prefix)"
        out = subprocess.run([env_python, "-c", code], capture_output=True, text=True, check=True)
        print(f"Venv python reports inside-venv, prefix: {out.stdout.strip()}")

        # Its site-packages is empty and separate from the system one
        sp = subprocess.run(
            [env_python, "-c", "import site; print(site.getsitepackages()[0])"],
            capture_output=True, text=True, check=True,
        ).stdout.strip()
        print(f"Venv site-packages: {sp}")
        print(f"  contents: {[p.name for p in Path(sp).iterdir()]}\n")

        # === What does `activate` do? ===
        activate = (env_dir / "bin" / "activate").read_text()
        path_line = next(line for line in activate.splitlines() if line.strip().startswith('PATH="$VIRTUAL_ENV/'))
        print(f"activate script key line: {path_line.strip()}")
        print("  -> it just prepends .venv/bin to PATH (and sets VIRTUAL_ENV)\n")

    # === pyproject.toml ===
    meta = tomllib.loads(PYPROJECT)["project"]
    print("pyproject.toml parsed:")
    print(f"  name={meta['name']} version={meta['version']}")
    print(f"  dependencies={meta['dependencies']}")
    print(f"  extras={meta['optional-dependencies']}")
    print(f"  console scripts={meta['scripts']}\n")

    # === Inspect installed packages ===
    # Same information `pip list` / `pip show` uses.
    dists = sorted(importlib.metadata.distributions(), key=lambda d: d.metadata["Name"].lower())
    print(f"Packages visible to this interpreter: {len(dists)}")
    for d in dists[:5]:
        print(f"  {d.metadata['Name']}=={d.version}")
    if dists:
        print("  ...")

    # === Typical project layout ===
    print(textwrap_layout())


def textwrap_layout() -> str:
    return """
Typical project layout ("src layout"):
  myproject/
  ├── .venv/                 # not committed
  ├── pyproject.toml
  ├── requirements.txt       # optional: pinned deps for deployment
  ├── src/mytool/__init__.py
  ├── src/mytool/cli.py
  └── tests/test_cli.py      # run with: python -m pytest
"""


if __name__ == "__main__":
    main()
