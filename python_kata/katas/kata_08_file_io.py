# Kata: Files & pathlib - Brief code, verbose comments
#
# pathlib.Path is the modern way to handle paths and files. Open files in a
# `with` block so they get closed, and pass encoding= for text.
#
# Key concepts:
# - Join paths with /; .name, .stem, .suffix, .parent
# - read_text / write_text for small files
# - open() modes: "r" read, "w" overwrite, "a" append, "b" binary
# - Loop over a file to read it line by line
# - mkdir, iterdir, glob for directories
# - json and csv for structured data

import csv
import json
import tempfile
from pathlib import Path

print("=== Files & pathlib Kata ===\n")

p = Path("/home/user/projects/app/main.tar.gz")
print(f"name={p.name} stem={p.stem} suffix={p.suffix} parent={p.parent}")
print(f"join: {Path('/etc') / 'nginx' / 'nginx.conf'}")

with tempfile.TemporaryDirectory() as tmp:  # Deleted when the block ends
    base = Path(tmp)

    # === Text ===
    notes = base / "notes.txt"
    notes.write_text("first line\nsecond line\n", encoding="utf-8")
    with notes.open("a", encoding="utf-8") as f:
        f.write("appended line\n")
    with notes.open(encoding="utf-8") as f:
        for number, line in enumerate(f, start=1):
            print(f"  {number}: {line.rstrip()}")  # rstrip drops the "\n"
    print(f"exists={notes.exists()}, size={notes.stat().st_size} bytes")

    # === Binary ===
    blob = base / "data.bin"
    blob.write_bytes(bytes(range(8)))
    print(f"bytes: {list(blob.read_bytes())}")

    # === Directories ===
    (base / "src" / "pkg").mkdir(parents=True)  # Like mkdir -p
    for name in ("a.py", "b.txt", "pkg/c.py"):
        (base / "src" / name).touch()
    print(f"\niterdir: {sorted(x.name for x in (base / 'src').iterdir())}")
    print(f"glob *.py: {sorted(x.name for x in (base / 'src').glob('*.py'))}")
    print(f"rglob *.py (recursive): {sorted(x.name for x in base.rglob('*.py'))}")

    # === JSON ===
    config = {"name": "app", "debug": True, "ports": [80, 443]}
    (base / "config.json").write_text(json.dumps(config, indent=2), encoding="utf-8")
    loaded = json.loads((base / "config.json").read_text(encoding="utf-8"))
    print(f"\nJSON round trip equal: {loaded == config}")

    # === CSV (newline="" lets the csv module handle line endings) ===
    with (base / "people.csv").open("w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=["name", "age"])
        writer.writeheader()
        writer.writerows([{"name": "alice", "age": 30}, {"name": "bob", "age": 25}])
    with (base / "people.csv").open(newline="", encoding="utf-8") as f:
        rows = list(csv.DictReader(f))
    print(f"CSV rows (values come back as strings): {rows}")
