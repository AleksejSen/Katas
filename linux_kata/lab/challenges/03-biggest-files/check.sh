#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

check_answer 03-top5.txt "$(cat "$STATE/top5")" "5 largest files, largest first"
check_answer 03-bigdir.txt "$(cat "$STATE/bigdir")" "biggest subdirectory"
check_answer 03-count.txt "$(cat "$STATE/count")" "number of files > 10M"
check_answer 03-logs-mb.txt "$(cat "$STATE/logsmb")" "total size of .log files in MB"

left=0; while read -r f; do [[ -e $f ]] && left=$((left+1)); done < "$STATE/oldtmp"
[[ $left == 0 ]] && pass "old .tmp files deleted" || fail "old .tmp files deleted  ($left still there)"
gone=0; while read -r f; do [[ -e $f ]] || gone=$((gone+1)); done < "$STATE/newtmp"
[[ $gone == 0 ]] && pass "recent .tmp files kept" || fail "recent .tmp files kept  ($gone were deleted!)"

empty=$(find /srv/data/cache -mindepth 1 -type d -empty | wc -l)
[[ $empty == 0 ]] && pass "no empty directories in cache" || fail "no empty directories in cache  ($empty left)"
[[ -f /srv/data/cache/thumbs/2024/03/thumb1.jpg ]] && pass "non-empty cache dirs kept" || fail "non-empty cache dirs kept"
[[ -f /srv/data/backups/db/prod-dump-2024-01.sql ]] && pass "big files untouched" || fail "big files untouched (you were only asked to report them)"

finish
