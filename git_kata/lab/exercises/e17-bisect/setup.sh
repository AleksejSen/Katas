#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

fresh_dirs
ensure_identity

topics=(intro install usage config api cli faq tips errors logging cache auth
        tests deploy backup metrics i18n themes plugins search export import
        upgrade security privacy support roadmap credits license changelog)

# manual/: the logo turned red somewhere in 30 commits
new_repo "$P/manual"
put logo.txt "shape: circle" "color: blue"
save "Add logo" logo.txt
git tag v1.0
for i in $(seq 1 30); do
    put "docs/${topics[i-1]}.md" "# ${topics[i-1]}"
    git add "docs/${topics[i-1]}.md"
    if (( i == 19 )); then put logo.txt "shape: circle" "color: red"; git add logo.txt; fi
    commit "Write ${topics[i-1]} docs"
    (( i == 19 )) && git rev-parse HEAD > "$STATE/manual_bad"
done

# auto/: multiply broke somewhere in 50 commits; one commit does not even build
new_repo "$P/auto"
put calc.py "def add(a, b):" "    return a + b" "" "" "def multiply(a, b):" "    return a * b"
cat > test.sh <<'SH'
#!/bin/sh
# exit 0 = good, 1 = bad, 125 = cannot test this commit
[ -e BROKEN ] && exit 125
python3 -B -c 'import calc; assert calc.multiply(3, 4) == 12'
SH
chmod +x test.sh
save "Add calc" calc.py test.sh
git tag v2.0
for i in $(seq 1 50); do
    msg="Update changelog ($i)"
    if (( i != 37 )); then echo "change $i" >> CHANGES.txt; git add CHANGES.txt; fi
    case $i in
        31) put BROKEN "half a refactoring"; git add BROKEN ;;
        32) git rm -q BROKEN ;;
        37) put calc.py "def add(a, b):" "    return a + b" "" "" "def multiply(a, b):" "    return sum([a] * b) - (b > 3)"
            git add calc.py; msg="Simplify multiply" ;;
    esac
    commit "$msg"
    (( i == 37 )) && git rev-parse HEAD > "$STATE/auto_bad"
done
git rev-parse HEAD > "$STATE/auto_top"

give_to_student
