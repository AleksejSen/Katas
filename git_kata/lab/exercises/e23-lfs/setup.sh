#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

fresh_dirs
ensure_identity

# bytes <file> <size> <seed>: reproducible binary content
bytes() { python3 -c "import random,sys; random.seed($3); sys.stdout.buffer.write(random.randbytes($2))" > "$1"; }

git init -q --bare -b main "$P/server.git"
new_repo "$P/assets"
put README.md "# Game assets"; save "Initial commit" README.md
bytes video.bin 1500000 1; save "Add intro video" video.bin
put README.md "# Game assets" "" "The intro video is video.bin."; save "Update README" README.md
git remote add origin "$P/server.git"
mkdir -p "$P/incoming"
bytes "$P/incoming/design.psd" 400000 2
stat -c %s "$P/incoming/design.psd" > "$STATE/psd_size"

give_to_student
