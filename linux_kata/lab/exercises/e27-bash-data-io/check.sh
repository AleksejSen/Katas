#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
cd "$P" || exit 1
T=$(mktemp -d) && chown student: "$T"
trap 'rm -rf "$T"' EXIT

run() {  # run <script> [args...] as student in ~/practice/e27 → $out $err $rc
    out=$(cd "$P" && sudo -u student -H bash "$@" 2>"$T/.err"); rc=$?
    err=$(cat "$T/.err")
}
runin() {  # runin <dir> <command...>: like run, but from another directory and without "bash"
    local dir=$1; shift
    out=$(cd "$dir" && sudo -u student -H "$@" 2>"$T/.err"); rc=$?
    err=$(cat "$T/.err")
}
expect() {  # expect <label> <rc> <stdout> [stderr-regex]
    local ok=1
    [[ $rc == "$2" ]] || ok=0
    [[ $3 == '*' || $out == "$3" ]] || ok=0
    [[ -z ${4:-} || $err =~ $4 ]] || ok=0
    (( ok )) && pass "$1" || fail "$1  (exit $rc, stdout: $(head -c 80 <<< "$out" | tr '\n' '|'), stderr: ${err:0:60})"
}
uses() {  # uses <file> <ERE> <label>
    grep -qE -- "$2" "$1" && pass "$3" || fail "$3"
}
own() { chown -R student: "$@"; }

# 1 topusers.sh
run topusers.sh auth.log
expect "1 failed logins per user, sorted" 0 $'alice         5\ncarol         5\nbob           3\ndave          1'
printf '2026-12-01T00:00:00 zed ok\n' > "$T/ok.log" && own "$T/ok.log"
run topusers.sh "$T/ok.log";  expect "1 no failures" 0 "no failures"
run topusers.sh;              expect "1 no argument: usage" 2 '' 'usage'
uses topusers.sh 'declare +-A' "1 uses an associative array (declare -A)"
uses topusers.sh 'printf' "1 uses printf"

# 2 table.sh
run table.sh hosts.csv
expect "2 aligned table, total, joined host list" 0 "$(printf '%-10s %4s %8s  %s\n' HOST CPUS MEM_MB ROLE web01 4 8192 web web02 4 8192 web db01 16 65536 db cache01 2 4096 cache; printf '%-10s %4d %8d\n' TOTAL 26 86016; echo 'hosts (4): web01,web02,db01,cache01')"
run table.sh /nope;  expect "2 unreadable file: exit 1" 1 '' 'cannot read'
uses table.sh '\+=\(' "2 appends to an array with +=( )"

# 3 mkconf.sh
run mkconf.sh shop 8080 prod
expect "3 config from a here-document" 0 '# generated for shop (prod) - do not edit
server {
    listen 8080;
    server_name shop.example.com;
    access_log /var/log/nginx/shop-prod.log;
    location / {
        proxy_set_header Host $host;
        proxy_pass http://127.0.0.1:9080;
    }
}'
run mkconf.sh blog 3000; [[ $out == *"(dev)"* && $out == *"blog-dev.log"* && $out == *":4000;"* ]] \
    && pass "3 ENV defaults to dev" || fail "3 ENV defaults to dev"
run mkconf.sh;          [[ $rc != 0 && $err == *usage* ]] && pass "3 missing NAME: \${1:?usage...}" || fail "3 missing NAME: \${1:?usage...}"
run mkconf.sh shop;     [[ $rc != 0 && $err == *usage* ]] && pass "3 missing PORT" || fail "3 missing PORT"
run mkconf.sh shop x;   expect "3 port not a number: usage, exit 2" 2 '' 'usage'
uses mkconf.sh '<< *-?["'"'"']?[A-Z_]+' "3 uses a here-document"
uses mkconf.sh '\$\{[12]:\?' "3 uses \${N:?message}"

# 4 url.sh
run url.sh https://example.com:8443/api/v1;  expect "4 full URL" 0 "scheme=https host=example.com port=8443 path=/api/v1"
run url.sh http://Intranet.Local/;           expect "4 default port 80, host lowercased" 0 "scheme=http host=intranet.local port=80 path=/"
run url.sh https://API.example.com;          expect "4 default port 443, default path /" 0 "scheme=https host=api.example.com port=443 path=/"
run url.sh ftp://x.org/f;                    expect "4 bad scheme" 2 '' 'bad url: ftp://x.org/f'
run url.sh 'https://host:port/';             expect "4 bad port" 2 '' 'bad url'
uses url.sh 'BASH_REMATCH' "4 uses BASH_REMATCH"

# 5 count.sh
run count.sh logs-tree;  expect "5 logs, other, hidden" 0 "logs=5 other=2 hidden=2"
mkdir -p "$T/empty" && own "$T/empty"
run count.sh "$T/empty"; expect "5 empty directory: all zero (nullglob)" 0 "logs=0 other=0 hidden=0"
run count.sh /nope;      expect "5 not a directory: exit 1" 1 '' 'not a directory'
uses count.sh 'globstar' "5 uses globstar"
uses count.sh 'extglob' "5 uses extglob"
grep -v '^\s*#' count.sh | grep -qE '\b(find|ls|wc)\b' && fail "5 no find, ls or wc: globs and arrays only" || pass "5 no find, ls or wc"

# 6 app.sh + lib.sh
runin "$T" "$P/app.sh"
expect "6 app.sh run from another directory" 0 "[INFO] lib 1.4 loaded
APP_ENV=prod DB_PASS=unset LEVEL=debug
[INFO] in /tmp
[INFO] still in $T
[INFO] LEVEL here: unset"
uses app.sh '^[^#]*(source|\.) ' "6 app.sh sources lib.sh"
uses app.sh '^[^#]*DB_PASS=' "6 app.sh sets DB_PASS (but does not export it)"
uses lib.sh '^\s*VERSION=1\.4' "6 lib.sh sets VERSION=1.4"
grep -qE '^\s*(function\s+)?log\s*(\(\))?\s*\{?' lib.sh && pass "6 lib.sh defines log" || fail "6 lib.sh defines log"

# 7 diffdirs.sh
run diffdirs.sh release-1.0 release-1.1
expect "7 differences, exit 1" 1 $'only in release-1.0: legacy.py\nonly in release-1.1: new feature.md\nonly in release-1.1: requirements.txt\nin both: 4'
run diffdirs.sh release-1.0 release-1.0;  expect "7 same directory: exit 0" 0 'in both: 5'
run diffdirs.sh release-1.0 /nope;        expect "7 not a directory: exit 1" 1 '' 'not a directory'
uses diffdirs.sh '<\(' "7 uses process substitution <( )"
grep -qE 'mktemp|/tmp/' diffdirs.sh && fail "7 no temporary files" || pass "7 no temporary files"

# 8 safe-count.sh
printf 'error one\nok\nerror two\n' > "$T/app.log" && own "$T/app.log"
run safe-count.sh "$T/app.log" error;  expect "8 two matches" 0 "2"
run safe-count.sh "$T/app.log" panic;  expect "8 no match is not an error" 0 "0"
run safe-count.sh "$T/nope.log" x;     expect "8 missing file: exit 2" 2 '' "cannot read $T/nope.log"
run safe-count.sh "$T" x;              expect "8 a directory: exit 2" 2 '' 'cannot read'
uses safe-count.sh 'PIPESTATUS|pipefail' "8 uses PIPESTATUS (or pipefail)"
uses safe-count.sh 'grep[^|]*\|[^|]*wc' "8 keeps the pipeline grep | wc -l"

# 9 runlog.sh
run runlog.sh "$T/run.log" sh -c 'echo out; echo err >&2; exit 3'
expect "9 only the summary on the terminal" 3 "sh exited 3 (log: $T/run.log)"
[[ $err == '' ]] && pass "9 nothing on stderr" || fail "9 nothing on stderr (got: ${err:0:60})"
run runlog.sh "$T/run.log" echo again
[[ $(cat "$T/run.log" 2>/dev/null) == $'=== start: sh -c echo out; echo err >&2; exit 3\nout\nerr\n=== end rc=3\n=== start: echo again\nagain\n=== end rc=0' ]] \
    && pass "9 log has both runs (appended), stdout and stderr" || fail "9 log content ($T/run.log is not right)"
run runlog.sh /root/x.log true;  expect "9 unwritable log: exit 2" 2 '' 'cannot write'
uses runlog.sh '^\s*exec\b.*>' "9 uses exec to redirect the whole script"

# 10 parallel.sh
s=$SECONDS
run parallel.sh web01 db-down web02 cache01 lb-down
(( SECONDS - s <= 3 )) && pass "10 runs the probes in parallel (5 hosts, ~1 s)" || fail "10 runs the probes in parallel (took $((SECONDS - s)) s)"
expect "10 results in argument order, exit 1" 1 $'web01 up\ndb-down down\nweb02 up\ncache01 up\nlb-down down\n3/5 up'
run parallel.sh a b;  expect "10 all up: exit 0" 0 $'a up\nb up\n2/2 up'
uses parallel.sh '\bwait\b' "10 uses wait"

# 11 menu.sh
out=$(cd "$P" && printf '1\n3\n7\n4\n2\n' | sudo -u student bash menu.sh 2>/dev/null); rc=$?
expect "11 select menu" 0 $'-> start\n-> status\ninvalid choice\nbye'
out=$(cd "$P" && printf '2\n' | sudo -u student bash menu.sh 2>/dev/null | grep -v '^$'); rc=$?   # select may print an empty line at EOF
expect "11 end of input (Ctrl-D) also says bye" 0 $'-> stop\nbye'
uses menu.sh '^\s*select\b' "11 uses select"

# 12 tree.sh
run tree.sh site
expect "12 recursive listing" 0 $'css/\n  style.css\ncurrent -> js\nindex.html\njs/\n  app.js\n  vendor/\n    lib.js\nreadme.txt'
mkdir -p "$T/t/a/b" && touch "$T/t/a/f" && own "$T/t"
run tree.sh "$T/t/";  expect "12 empty directories, trailing slash" 0 $'a/\n  b/\n  f'
grep -v '^\s*#' tree.sh | grep -qE '\bfind\b|\btree +[^.]|\bls +-[a-zA-Z]*R' && fail "12 no find, tree or ls -R" || pass "12 no find, tree or ls -R"

# 13 unlock.exp
if ! command -v expect >/dev/null; then
    fail "13 expect is not installed: run ./lab.sh rebuild on the host"
else
    rm -f .vault-seen
    runin "$P" expect unlock.exp deploy hunter2;  expect "13 first login (accepts the terms)" 0 "TOKEN=vlt-8f3a2c"
    runin "$P" expect unlock.exp deploy hunter2;  expect "13 second login (no terms question)" 0 "TOKEN=vlt-8f3a2c"
    runin "$P" expect unlock.exp deploy wrong;    expect "13 wrong password: exit 1" 1 '*'
    runin "$P" expect unlock.exp;                 expect "13 no arguments: usage, exit 2" 2 '*' 'usage'
    uses unlock.exp 'exp_continue' "13 handles the optional question with exp_continue"
fi

# 14 tally.sh
printf 'INFO a\nERROR b\nINFO c\nERROR d\nlast ERROR without newline' > "$T/t.log" && own "$T/t.log"
run tally.sh "$T/t.log";  expect "14 counts survive the loop (last line without newline too)" 0 "lines=5 errors=3"
run tally.sh "$T/nope";   expect "14 unreadable file: exit 1" 1 '' 'cannot read'
run tally.sh;             expect "14 no argument: usage, exit 2" 2 '' 'usage'
grep -v '^\s*#' tally.sh | grep -qE '\|\s*while\b' && fail "14 no pipe into the while loop" || pass "14 no pipe into the while loop"

# 15 pathinfo.sh
run pathinfo.sh /var/log/nginx/access.log.1 backup.tar.gz /home/student/.bashrc docs/ /etc
expect "15 dir, name, base, ext (trailing slash, no slash, /etc, hidden file)" 0 $'dir=/var/log/nginx name=access.log.1 base=access.log ext=1\ndir=. name=backup.tar.gz base=backup.tar ext=gz\ndir=/home/student name=.bashrc base=.bashrc ext=\ndir=. name=docs base=docs ext=\ndir=/ name=etc base=etc ext='
run pathinfo.sh 'my dir/.config.yml' README a/b/c.d/file
expect "15 spaces, hidden file with extension, dot in a directory name" 0 $'dir=my dir name=.config.yml base=.config ext=yml\ndir=. name=README base=README ext=\ndir=a/b/c.d name=file base=file ext='
run pathinfo.sh;  expect "15 no arguments: usage, exit 2" 2 '' 'usage'
noext() {  # noext <file> <label>: no external text tools outside comments
    grep -v '^\s*#' "$1" | grep -qwE 'basename|dirname|sed|awk|cut|tr|expr' && fail "$2" || pass "$2"
}
noext pathinfo.sh "15 parameter expansion only (no basename/dirname/sed/...)"

# 16 svc.sh
runin "$P" env WEB_API_IMAGE=shop:1.4 WEB_API_DEBUG=1 WEB_API_TOKEN=s3cr3tvalue bash svc.sh web-api
expect "16 all variables set" 0 'run web-api image=shop:1.4 port=8080 workers=2 --debug token=s3cr****'
runin "$P" env DB_IMAGE=postgres:16 DB_PORT=5432 DB_WORKERS=8 DB_DEBUG= bash svc.sh db
expect "16 values given, empty DEBUG means no --debug" 0 'run db image=postgres:16 port=5432 workers=8'
runin "$P" env WEB_API_PORT=1 bash svc.sh web-api
expect "16 missing IMAGE: exit 1" 1 '' 'WEB_API_IMAGE is not set'
runin "$P" env A_B_C_IMAGE= bash svc.sh a-b-c
expect "16 empty IMAGE: exit 1, every - becomes _" 1 '' 'A_B_C_IMAGE is not set'
run svc.sh 'Web;rm';  expect "16 bad NAME: usage, exit 2" 2 '' 'usage'
run svc.sh;           expect "16 no argument: usage, exit 2" 2 '' 'usage'
grep -q 'eval' svc.sh && fail "16 no eval (use \${!var})" || pass "16 no eval (use \${!var})"
noext svc.sh "16 parameter expansion only (no tr/sed/...)"

finish
