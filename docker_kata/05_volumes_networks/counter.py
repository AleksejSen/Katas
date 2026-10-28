"""Increment a counter stored in $DATA_DIR/count.txt (default: /tmp)."""

import os
from pathlib import Path

path = Path(os.environ.get("DATA_DIR", "/tmp")) / "count.txt"
count = int(path.read_text()) + 1 if path.exists() else 1
path.write_text(str(count))
print(f"This counter has run {count} time(s). Stored in {path}")
