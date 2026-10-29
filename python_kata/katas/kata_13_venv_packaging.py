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
