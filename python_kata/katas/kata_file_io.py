# Kata: Files & pathlib - Brief code, verbose comments
#
# REQUIREMENTS:
# - Python 3.12+ (Path.walk)
# - No external dependencies
#
# IMPORTS:
# - pathlib: object-oriented paths (std::filesystem::path equivalent)
# - shutil: copy / move / remove trees
# - tempfile: safe scratch directories
# - json / csv: common structured formats
#
# pathlib is the modern way to work with paths and files. Always open files
# with a `with` block so they are closed even if an error occurs, and always
# pass encoding= for text files.
#
# Key concepts:
# - Path objects: joining with /, parts, suffix, stem, parent
# - Reading/writing: read_text/write_text, open() with modes r/w/a/x/b
# - Iterating a file line by line (lazy, memory-friendly)
# - Directory operations: mkdir, iterdir, glob, rglob, walk
# - Metadata: exists, is_file, stat
# - shutil for copying/moving/removing
# - JSON and CSV round-trips

import csv
import json
import shutil
import tempfile
from pathlib import Path


def main() -> None:
    print("=== Files & pathlib Kata ===\n")

    # === Path basics (pure operations, no disk access) ===
    p = Path("/home/user/projects/app/main.tar.gz")
    print(f"name={p.name} stem={p.stem} suffix={p.suffix} suffixes={p.suffixes}")
    print(f"parent={p.parent} parts={p.parts[-2:]}")
    print(f"join with /: {Path('/etc') / 'nginx' / 'nginx.conf'}")
    print(f"with_suffix: {p.with_name('main.py').with_suffix('.txt')}")
    print(f"relative_to: {p.relative_to('/home/user')}")
    print(f"cwd={Path.cwd().name}/  home={Path.home()}\n")

    with tempfile.TemporaryDirectory() as tmp:
        base = Path(tmp)

        # === Writing and reading text ===
        notes = base / "notes.txt"
        notes.write_text("first line\nsecond line\n", encoding="utf-8")
        print(f"read_text: {notes.read_text(encoding='utf-8')!r}")

        # open() modes: r read, w write (truncate), a append, x create-only,
        # + read/write, b binary. The `with` block closes the file.
        with notes.open("a", encoding="utf-8") as f:
            f.write("appended line\n")
            print("printed into file", file=f)

        # Iterate lazily - only one line in memory at a time
        with notes.open(encoding="utf-8") as f:
            for number, line in enumerate(f, start=1):
                print(f"  {number}: {line.rstrip()}")

        try:
            with notes.open("x"):  # Exclusive create: fails if file exists
                pass
        except FileExistsError:
            print("mode 'x' refused to overwrite existing file\n")

        # === Binary files ===
        blob = base / "data.bin"
        blob.write_bytes(bytes(range(8)))
        with blob.open("rb") as f:
            f.seek(4)  # Jump to byte offset 4
            print(f"bytes from offset 4: {list(f.read())}\n")

        # === Directories ===
        (base / "src" / "pkg").mkdir(parents=True, exist_ok=True)  # Like mkdir -p
        for name in ("a.py", "b.py", "pkg/c.py", "README.md"):
            (base / "src" / name).touch()
        print(f"iterdir: {sorted(x.name for x in (base / 'src').iterdir())}")
        print(f"glob *.py: {sorted(x.name for x in (base / 'src').glob('*.py'))}")
        print(f"rglob *.py: {sorted(str(x.relative_to(base)) for x in base.rglob('*.py'))}")
        for root, dirs, files in (base / "src").walk():  # Like os.walk / find
            print(f"  walk {root.relative_to(base)}: dirs={dirs} files={sorted(files)}")
        print()

        # === Metadata ===
        st = notes.stat()
        print(f"exists={notes.exists()} is_file={notes.is_file()} is_dir={base.is_dir()}")
        print(f"size={st.st_size} bytes, mode={oct(st.st_mode & 0o777)}\n")

        # === Copy, move, delete ===
        copy = shutil.copy(notes, base / "notes_copy.txt")
        moved = Path(copy).rename(base / "renamed.txt")
        print(f"copied then renamed: {moved.name}, copy exists: {Path(copy).exists()}")
        shutil.copytree(base / "src", base / "backup")
        shutil.rmtree(base / "backup")  # rm -rf. Careful!
        moved.unlink()  # Delete a file
        moved.unlink(missing_ok=True)  # No error if already gone
        print(f"after cleanup: {sorted(x.name for x in base.iterdir())}\n")

        # === JSON ===
        cfg_path = base / "config.json"
        config = {"name": "app", "debug": True, "ports": [80, 443]}
        cfg_path.write_text(json.dumps(config, indent=2), encoding="utf-8")
        loaded = json.loads(cfg_path.read_text(encoding="utf-8"))
        print(f"JSON round-trip equal: {loaded == config}, ports={loaded['ports']}")

        # === CSV ===
        # newline="" is required by the csv module to handle line endings itself
        csv_path = base / "people.csv"
        with csv_path.open("w", newline="", encoding="utf-8") as f:
            writer = csv.DictWriter(f, fieldnames=["name", "age"])
            writer.writeheader()
            writer.writerows([{"name": "alice", "age": 30}, {"name": "bob", "age": 25}])
        with csv_path.open(newline="", encoding="utf-8") as f:
            rows = list(csv.DictReader(f))
        print(f"CSV rows (values are strings!): {rows}")
        print(f"Average age: {sum(int(r['age']) for r in rows) / len(rows)}")

    print(f"\nTemp dir removed automatically: {not Path(tmp).exists()}")


if __name__ == "__main__":
    main()
