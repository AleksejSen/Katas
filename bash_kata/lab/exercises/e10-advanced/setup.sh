#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

fresh_dirs
cd "$P" || exit 1

cat > app.conf <<'EOF'
# app.conf
name=$(touch /tmp/pwned)
port=8080

host=db.internal
greeting=hello world
# path=/old
path=/srv/app
EOF
printf '%s\n' one two three > three.txt
printf '%s\n' a b > two.txt
rm -f /tmp/pwned
for i in $(seq 1 10); do starter "q$i.sh" "task $i - see: kata task e10"; done

give_to_student
