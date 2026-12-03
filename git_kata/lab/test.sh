#!/usr/bin/env bash
# Test exercises and challenges in a separate container (git-kata-test):
#   1. kata start, then kata check must FAIL (nothing done yet)
#   2. run the ```bash blocks of SOLUTION.md as student
#   3. kata check must PASS
#
# Usage: ./test.sh [id...]      (no ids: every exercise, then every challenge)
#        KEEP=1 ./test.sh e1    leave the test container running afterwards
set -uo pipefail

HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
export LAB_NAME=git-kata-test
"$HERE/lab.sh" up >/dev/null

run() { docker exec -u student -w /home/student "$LAB_NAME" "$@"; }

if (( $# == 0 )); then
    set -- $(cd "$HERE" && { ls -d exercises/*/; ls -d challenges/*/; } 2>/dev/null | xargs -n1 basename | cut -d- -f1)
fi

failed=()
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
for id in "$@"; do
    dir=$(cd "$HERE" && ls -d exercises/"$id"-*/ challenges/"$id"-*/ 2>/dev/null | head -n1)
    [[ -z $dir ]] && { echo "?? $id: no such exercise"; failed+=("$id"); continue; }
    name=$(basename "$dir")
    printf '%-32s ' "$name"

    run kata start "$id" >/dev/null 2>&1
    if run kata check "$id" >/dev/null 2>&1; then
        echo "FAIL (passes before the solution)"; failed+=("$id"); continue
    fi
    unsolved=$(run kata check "$id" 2>&1 | grep -c '✘')

    awk '/^```bash$/{on=1;next} /^```/{on=0} on' "$HERE/$dir/SOLUTION.md" > $tmp/solution.sh
    docker cp $tmp/solution.sh "$LAB_NAME:/tmp/solution.sh" >/dev/null
    docker exec "$LAB_NAME" chmod 755 /tmp/solution.sh
    run bash -e /tmp/solution.sh > $tmp/solution.log 2>&1 || {
        echo "FAIL (solution script stopped, last lines below)"; tail -n 5 "$tmp/solution.log" | sed "s/^/      /"; failed+=("$id"); continue; }

    out=$(run kata check "$id" 2>&1)
    if [[ $? == 0 ]]; then
        echo "ok   ($(grep -c '✔' <<< "$out") checks, $unsolved failed before)"
    else
        echo "FAIL"; grep '✘' <<< "$out" | sed 's/^/      /'; failed+=("$id")
    fi
done

[[ ${KEEP:-0} == 1 ]] || docker rm -f "$LAB_NAME" >/dev/null
(( ${#failed[@]} == 0 )) || { echo "Failed: ${failed[*]}"; exit 1; }
