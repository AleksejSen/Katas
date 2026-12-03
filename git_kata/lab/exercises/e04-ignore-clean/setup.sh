#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

fresh_dirs
ensure_identity

new_repo "$P/site"
put index.html "<h1>Site</h1>"
put src/app.js "console.log('hi')"
put debug.log "DEBUG committed by mistake"
save "Initial site" index.html src/app.js debug.log

# Build output, dependencies, logs, secrets, temp and editor files
put build/app.min.js "minified"
put build/app.min.js.map "{}"
put node_modules/left-pad/index.js "module.exports = 1"
put app.log "log line"
put logs/error.log "error line"
put important.log "this log is part of the docs and must be tracked"
put .env "API_KEY=secret"
put a.tmp "tmp"
put src/cache.tmp "tmp"
put .index.html.swp "vim swap file"
put docs/draft.md "my personal draft"
put TODO "top-level todo, private"
put src/TODO "todo for src, shared with the team"
# Junk that is not ignored: for git clean
put notes.txt "scratch notes"
put scratch/try.js "experiment"
put scratch/old/try2.js "experiment"

give_to_student
