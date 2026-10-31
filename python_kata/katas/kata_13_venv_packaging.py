# Kata: Virtual Environments & Packaging - Brief code, verbose comments
#
# REQUIREMENTS:
# - Python 3.11+ (tomllib), Linux/macOS paths (bin/)
#
# A virtual environment (venv) is a folder with its own Python and its own
# installed packages, so each project's dependencies stay separate.
#
# Everyday shell commands:
#
#   python3 -m venv .venv                      # create, once per project
#   source .venv/bin/activate                  # activate (puts .venv/bin first in PATH)
#   python -m pip install requests             # install into the venv
#   python -m pip freeze > requirements.txt    # save exact versions
#   python -m pip install -r requirements.txt  # recreate them elsewhere
#   python -m pip install -e .                 # install your own project, editable
#   deactivate                                 # leave
#
# Add .venv/ to .gitignore: environments are rebuilt, never committed.
#
# Key concepts:
# - sys.prefix != sys.base_prefix means "running inside a venv"
# - Activating is optional: .venv/bin/python works directly
# - pyproject.toml describes your project: name, version, dependencies, commands
#
# THEORY
#
# Why environments
#   Every interpreter has ONE site-packages folder. Project A needs lib 1.x and
#   project B needs 2.x: they can't share it. On Linux the system Python
#   belongs to the distribution, and pip refuses to touch it (PEP 668,
#   "externally-managed-environment").
#
# How a venv works
#   The folder holds pyvenv.cfg (it names the base interpreter as "home"),
#   bin/python (a link to that interpreter) and an empty site-packages. When
#   Python starts it finds pyvenv.cfg next to its executable, sets sys.prefix
#   to the venv and puts the venv's site-packages on sys.path. The standard
#   library still comes from the base install. Activating only changes PATH and
#   the prompt: there's no magic, and .venv/bin/python works without it.
#
# python -m pip
#   Runs the pip of exactly that interpreter. A bare `pip` might belong to a
#   different Python on your PATH.
#
# Ranges vs pins
#   pyproject.toml states what your code is compatible with ("requests>=2.31").
#   A requirements.txt from pip freeze, or a lock file, pins exact versions so
#   an application installs the same everywhere. Libraries use ranges, apps
#   pin. "~=1.4" means ">=1.4, <2.0".
#
# Building and installing
#   [build-system] in pyproject.toml names a build backend (setuptools,
#   hatchling...). `python -m build` makes a wheel (.whl: a zip whose files are
#   ready to copy into site-packages) and an sdist (source archive). pip
#   installs wheels; from source it builds a wheel first. An editable install
#   (-e) points the import system at your source folder, so edits apply without
#   reinstalling.
#
# Entry points
#   [project.scripts] makes pip write a small launcher into bin/ that imports
#   mytool.cli and calls main().
#
# Other tools
#   uv (fast pip + venv + lock files), pipx (install CLI apps in their own
#   venvs), poetry. All build on the same venv and wheel standards.

import subprocess
import sys
import tempfile
import tomllib
import venv
from pathlib import Path

PYPROJECT = """
[project]
name = "mytool"
version = "0.1.0"
dependencies = ["requests>=2.31"]

[project.optional-dependencies]
dev = ["pytest"]                  # pip install -e ".[dev]"

[project.scripts]
mytool = "mytool.cli:main"        # Installs a `mytool` command
"""

print("=== Virtual Environments & Packaging Kata ===\n")
print(f"interpreter: {sys.executable}")
print(f"inside a venv: {sys.prefix != sys.base_prefix}")

with tempfile.TemporaryDirectory() as tmp:
    env_dir = Path(tmp) / ".venv"
    venv.create(env_dir, with_pip=False)  # = python3 -m venv .venv --without-pip (faster)
    print(f"\ncreated venv: {sorted(p.name for p in env_dir.iterdir())}")

    env_python = env_dir / "bin" / "python"
    out = subprocess.run([env_python, "-c", "import sys; print(sys.prefix != sys.base_prefix)"],
                         capture_output=True, text=True)
    print(f"venv's own python says inside a venv: {out.stdout.strip()}")

project = tomllib.loads(PYPROJECT)["project"]
print(f"\npyproject.toml: {project['name']} {project['version']}, needs {project['dependencies']}")
print(f"commands it installs: {project['scripts']}")
