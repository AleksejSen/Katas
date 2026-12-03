#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

fresh_dirs
ensure_identity

new_repo "$P/proj"
printf '#!/bin/sh\r\necho "hello"\r\n' > script.sh        # committed from Windows, with CRLF
printf '@echo off\necho hello\n' > run.bat
printf '\x89PNG\r\n\x1a\n\x00\x00\x00\x0dIHDR' > logo.png
put tests/test_app.sh "echo test"
put app.sh "echo app"
printf 'first line\n' | gzip -n > data.txt.gz
put CHANGELOG.md "# Changelog" "- 1.0: first release"
put config/local.ini "[db]" "host = localhost"
save "Initial commit" script.sh run.bat logo.png tests/test_app.sh app.sh data.txt.gz CHANGELOG.md config/local.ini
printf 'first line\nsecond line\n' | gzip -n > data.txt.gz
save "Add a line to the data" data.txt.gz

git switch -q -c feature
put CHANGELOG.md "# Changelog" "- feature: add search" "- 1.0: first release"
put config/local.ini "[db]" "host = feature-db.example"
save "Add search" CHANGELOG.md config/local.ini
git switch -q main
put CHANGELOG.md "# Changelog" "- main: fix login" "- 1.0: first release"
put config/local.ini "[db]" "host = main-db.example"
save "Fix login" CHANGELOG.md config/local.ini
git show main:config/local.ini > "$STATE/local_ini"
git rev-parse main > "$STATE/main"; git rev-parse feature > "$STATE/feature"

give_to_student
