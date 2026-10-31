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
#
# THEORY
#
# Layers under open()
#   The OS gives Python a file descriptor (a small int). Python wraps it in
#   layers: FileIO (raw bytes) -> BufferedReader/Writer (memory buffer) ->
#   TextIOWrapper (decoding and newlines). Binary mode "b" stops before the
#   text layer and gives you bytes.
#
# Buffering and closing
#   write() fills a buffer in memory; the data reaches the OS on flush() or
#   close(). If the program crashes before close, the tail can be lost. `with`
#   closes the file even on an exception. Data handed to the OS reaches the
#   disk later; os.fsync(f.fileno()) forces it.
#
# Always pass encoding=
#   Text mode decodes with the locale's encoding when you don't say, so the
#   same file reads differently on another machine. encoding="utf-8" makes it
#   predictable (UTF-8 is planned to become the default, PEP 686).
#
# Newlines
#   Text mode reads \n, \r\n and \r all as \n, and writes \n as the platform's
#   line ending. The csv module writes its own \r\n, so open CSV files with
#   newline="" to stop a second translation.
#
# Reading big files
#   A file object is an iterator of lines that reads in chunks: `for line in f`
#   uses constant memory even for a 10 GB log. read() and read_text() load
#   everything at once; fine for small files only.
#
# Paths
#   Path objects are immutable and join with /. PurePath does path math without
#   touching the disk. A relative path is relative to the current working
#   directory, NOT the script's folder: use Path(__file__).parent / "data.txt"
#   for files next to the script.
#
# JSON
#   JSON maps dict<->object, list<->array, str, int/float, True/False<->
#   true/false, None<->null. Tuples come back as lists and dict keys always
#   become strings. For arbitrary Python objects there is pickle, but never
#   unpickle untrusted data: it can run code.
#
# Atomic writes
#   Writing in place leaves a half-written file if the program dies midway.
#   Write to a temporary file, then os.replace() it over the old one (kata 25).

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
