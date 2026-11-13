#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

check_answer 10-password-file.txt /etc/app/database/replica.conf "file with the plaintext password"

left=$(grep -rl --include='*.conf' 'debug=true' /etc/app | wc -l)
[[ $left == 0 ]] && pass "no debug=true left in .conf files" || fail "no debug=true left in .conf files  ($left files)"
ok=1; paste -d' ' "$STATE/debugfiles" "$STATE/debugsums" | while read -r f sum; do
    [[ $(md5sum < "$f" | cut -d' ' -f1) == "$sum" ]] || exit 1
done || ok=0
[[ $ok == 1 ]] && pass "only the debug lines changed" || fail "only the debug lines changed  (something else was modified)"
grep -q '^debug_toolbar=true$' /etc/app/features/flags.conf && pass "debug_toolbar=true untouched" || fail "debug_toolbar=true untouched  (your pattern was too broad)"
md5sum -c --quiet "$STATE/examples" &>/dev/null && pass ".example files unchanged" || fail ".example files unchanged"

check_answer 10-recent.txt "$(cat "$STATE/recent")" "files modified in the last 24h"

S=$(cat "$STATE/suid")
check_answer 10-suid.txt "$S" "path of the rogue SUID program"
if [[ -f $S ]]; then
    [[ -u $S ]] && fail "SUID bit removed" || pass "SUID bit removed"
else
    fail "file kept for forensics (it was deleted)"
fi

check_answer 10-nouser.txt "$(cat "$STATE/nouser")" "number of orphaned files"
n=$(find /opt/legacy -nouser -o -nogroup | wc -l)
[[ $n == 0 ]] && pass "orphaned files now owned by root" || fail "orphaned files now owned by root  ($n left)"
ok=1; while read -r f; do [[ $(stat -c %U:%G "$f") == root:root ]] || ok=0; done < "$STATE/nouserfiles"
[[ $ok == 1 ]] && pass "owner and group are root:root" || fail "owner and group are root:root"

check_answer 10-bash-users.txt "$(awk -F: '$7 == "/bin/bash" {print $1}' /etc/passwd | sort)" "accounts with /bin/bash"

finish
