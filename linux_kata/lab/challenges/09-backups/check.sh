#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

A=/backup/website.tar.gz
if [[ -f $A ]] && gzip -t "$A" 2>/dev/null; then
    pass "$A exists and is gzip-compressed"
    list=$(tar -tzf "$A" | sed 's:^\./::')
    grep -qx 'website/index.html' <<<"$list" && pass "archive paths start with website/" \
        || fail "archive paths start with website/  (found e.g. $(head -1 <<<"$list"))"
    grep -q 'website/config/app.conf' <<<"$list" && grep -q 'website/img/photo1.jpg' <<<"$list" \
        && pass "archive contains the site" || fail "archive contains the site"
    grep -q '\.log$' <<<"$list" && fail "no .log files in the archive" || pass "no .log files in the archive"
    grep -q '/cache\(/\|$\)' <<<"$list" && fail "no cache directory in the archive" || pass "no cache directory in the archive"
else
    fail "$A exists and is gzip-compressed"
fi

check_answer 09-count.txt "$(cat "$STATE/count")" "number of files in the release"
check_answer 09-version.txt "$(cat "$STATE/version")" "version in the release config"

r=$(find /tmp/restore -type f 2>/dev/null)
if [[ $(wc -l <<<"$r") == 1 && $r == */config/app.conf ]] && grep -q "version=$(cat "$STATE/version")" "$r"; then
    pass "only config/app.conf restored to /tmp/restore"
else
    fail "only config/app.conf restored to /tmp/restore  (found $(grep -c . <<<"$r") files)"
fi

if [[ -d /backup/mirror ]] && diff -r --exclude=access.log --exclude=access.log.gz /srv/website /backup/mirror >/dev/null 2>&1; then
    pass "mirror matches /srv/website"
else
    fail "mirror matches /srv/website"
fi
[[ -e /backup/mirror/old-page.html ]] && fail "stale old-page.html removed from mirror" || pass "stale old-page.html removed from mirror"

L=/srv/website/logs
[[ -f $L/access.log.gz && ! -e $L/access.log ]] && pass "access.log compressed to access.log.gz" \
    || fail "access.log compressed to access.log.gz (and the original gone)"
check_answer 09-posts.txt "$(cat "$STATE/posts")" "number of POST lines"

finish
