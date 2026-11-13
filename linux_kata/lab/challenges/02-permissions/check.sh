#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

expect_stat() { # path format expected label
    local got
    got=$(stat -c "$2" "$1" 2>/dev/null)
    [[ $got == "$3" ]] && pass "$4" || fail "$4  (found: ${got:-missing})"
}

# 1. shared folder: 2770 root:webteam
expect_stat /srv/shared %U:%G root:webteam "/srv/shared owned by root:webteam"
expect_stat /srv/shared %a 2770 "/srv/shared mode is rwxrws--- (2770)"

# 2. uploads recursively www-data
bad=$(find /srv/app/uploads \( ! -user www-data -o ! -group www-data \) | wc -l)
[[ $bad == 0 ]] && pass "everything in uploads is www-data:www-data" || fail "everything in uploads is www-data:www-data  ($bad items are not)"

# 3. secrets
expect_stat /srv/app/config/secrets.env %a 600 "secrets.env is 600"
expect_stat /srv/app/config/secrets.env %U root "secrets.env still owned by root"

# 4. deploy.sh
expect_stat /srv/app/bin/deploy.sh %a 750 "deploy.sh is 750"

# 5. world-writable: none left, other bits unchanged
left=$(find /srv/app -path /srv/app/tmp -prune -o -perm -o+w -print | wc -l)
[[ $left == 0 ]] && pass "no world-writable files left in /srv/app" || fail "no world-writable files left in /srv/app  ($left remain)"
ok=1
while read -r f mode; do
    want=$(printf '%o' $(( 8#$mode & ~8#002 )))
    [[ $(stat -c %a "$f" 2>/dev/null) == "$want" ]] || ok=0
done < "$STATE/ww"
[[ $ok == 1 ]] && pass "only the 'others write' bit was removed" || fail "only the 'others write' bit was removed (other permissions changed too)"
check_answer 02-world-writable.txt "$(wc -l < "$STATE/ww")" "number of world-writable files"

# 6. sticky tmp
expect_stat /srv/app/tmp %a 1777 "/srv/app/tmp is 1777 (sticky)"

finish
