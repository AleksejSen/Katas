#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

fresh_dirs
pkill -u student -fx 'sleep 4242' 2>/dev/null || true

cat > "$P/fixme.txt" <<'EOF'
ehco "shotrcuts aer fats" > ~/practcie/e00/done.txt
EOF

# Plant a history line to search for (once)
H=/home/student/.bash_history
touch "$H"
grep -q vault "$H" || {
    printf '%s\n' 'ls -la /srv' \
        'echo "vault code is 7351" > /dev/null   # do not share' \
        'df -h' 'uptime' >> "$H"
}
chown student:student "$H"

give_to_student
