# Solution: bash data, expansion and I/O

One possible version of each script.

```bash
cd ~/practice/e27

# 1 ---------------------------------------------------------------
cat > topusers.sh <<'SH'
#!/usr/bin/env bash
# topusers.sh FILE - failed logins per user, most first
(( $# == 1 )) || { echo "usage: topusers.sh FILE" >&2; exit 2; }
[[ -r $1 ]] || { echo "error: cannot read $1" >&2; exit 1; }

declare -A failed=()                     # user -> number of failures
while read -r _ user action; do          # _ = the timestamp, ignored
    if [[ $action == failed ]]; then
        failed[$user]=$(( ${failed[$user]:-0} + 1 ))
    fi
done < "$1"

if (( ${#failed[@]} == 0 )); then
    echo "no failures"
    exit 0
fi
for user in "${!failed[@]}"; do           # ${!map[@]} = the keys (in no particular order)
    printf '%-10s%5d\n' "$user" "${failed[$user]}"
done | sort -k2,2nr -k1,1                 # so sort: count high→low, then name
SH

# 2 ---------------------------------------------------------------
cat > table.sh <<'SH'
#!/usr/bin/env bash
# table.sh FILE.csv - host inventory as an aligned table
(( $# == 1 )) || { echo "usage: table.sh FILE" >&2; exit 2; }
[[ -r $1 ]] || { echo "error: cannot read $1" >&2; exit 1; }

hosts=()
cpus_total=0 mem_total=0
printf '%-10s %4s %8s  %s\n' HOST CPUS MEM_MB ROLE
{
    read -r _                                         # skip the header line
    while IFS=, read -r host cpus mem role || [[ -n $host ]]; do
        [[ -z $host ]] && continue
        printf '%-10s %4d %8d  %s\n' "$host" "$cpus" "$mem" "$role"
        hosts+=("$host")
        cpus_total=$((cpus_total + cpus))
        mem_total=$((mem_total + mem))
    done
} < "$1"
printf '%-10s %4d %8d\n' TOTAL "$cpus_total" "$mem_total"
joined=$(IFS=,; echo "${hosts[*]}")                   # "${a[*]}" joins with the 1st char of IFS
echo "hosts (${#hosts[@]}): $joined"
SH

# 3 ---------------------------------------------------------------
cat > mkconf.sh <<'SH'
#!/usr/bin/env bash
# mkconf.sh NAME PORT [ENV] - nginx server block for an app
name=${1:?usage: mkconf.sh NAME PORT [ENV]}
port=${2:?usage: mkconf.sh NAME PORT [ENV]}
env=${3:-dev}
[[ $port =~ ^[0-9]+$ ]] || { echo "usage: mkconf.sh NAME PORT [ENV]  (PORT is a number)" >&2; exit 2; }

cat <<EOF
# generated for $name ($env) - do not edit
server {
    listen $port;
    server_name $name.example.com;
    access_log /var/log/nginx/$name-$env.log;
    location / {
        proxy_set_header Host \$host;
        proxy_pass http://127.0.0.1:$((port + 1000));
    }
}
EOF
SH

# 4 ---------------------------------------------------------------
cat > url.sh <<'SH'
#!/usr/bin/env bash
# url.sh URL - split an http(s) URL into its parts
(( $# == 1 )) || { echo "usage: url.sh URL" >&2; exit 2; }
re='^(https?)://([A-Za-z0-9.-]+)(:([0-9]+))?(/.*)?$'
[[ $1 =~ $re ]] || { echo "error: bad url: $1" >&2; exit 2; }

scheme=${BASH_REMATCH[1]}
host=${BASH_REMATCH[2],,}                 # ,, = lower case
port=${BASH_REMATCH[4]}                   # group 4: the digits inside group 3
path=${BASH_REMATCH[5]:-/}
if [[ -z $port ]]; then
    case $scheme in
        https) port=443 ;;
        http)  port=80 ;;
    esac
fi
echo "scheme=$scheme host=$host port=$port path=$path"
SH

# 5 ---------------------------------------------------------------
cat > count.sh <<'SH'
#!/usr/bin/env bash
# count.sh DIR - count log files, other files and hidden entries
(( $# == 1 )) || { echo "usage: count.sh DIR" >&2; exit 2; }
[[ -d $1 ]] || { echo "error: not a directory: $1" >&2; exit 1; }
shopt -s globstar nullglob extglob       # must come before the lines that use them
cd "$1" || exit 1

logs=(**/*.log)                          # recursive; hidden files and dirs are skipped
other=()
for f in !(*.log); do                    # everything NOT matching *.log (not hidden)
    [[ -f $f && ! -L $f ]] && other+=("$f")
done
hidden=(.[!.]* ..?*)                     # dot entries, but not . and ..
echo "logs=${#logs[@]} other=${#other[@]} hidden=${#hidden[@]}"
SH

# 6 ---------------------------------------------------------------
cat > lib.sh <<'SH'
#!/usr/bin/env bash
# lib.sh - shared helpers. Source it ("source lib.sh"); running it does nothing.
# shellcheck disable=SC2034  # used by the scripts that source this file
VERSION=1.4

log() {   # log LEVEL MESSAGE
    echo "[$1] $2"
}
SH

cat > app.sh <<'SH'
#!/usr/bin/env bash
# app.sh - uses lib.sh, shows what a child process inherits
here=$(dirname "$(realpath "${BASH_SOURCE[0]}")")   # the script's own directory
# shellcheck source=lib.sh
source "$here/lib.sh"

export APP_ENV=prod          # exported: child processes see it
# shellcheck disable=SC2034  # (unused on purpose)
DB_PASS=s3cret               # not exported: only this script sees it

log INFO "lib $VERSION loaded"
LEVEL=debug "$here/child.sh"            # LEVEL only for this one command
( cd /tmp && log INFO "in $PWD" )       # a subshell: its cd doesn't leak out
log INFO "still in $PWD"
log INFO "LEVEL here: ${LEVEL-unset}"
SH

# 7 ---------------------------------------------------------------
cat > diffdirs.sh <<'SH'
#!/usr/bin/env bash
# diffdirs.sh A B - which names exist in only one of two directories
(( $# == 2 )) || { echo "usage: diffdirs.sh A B" >&2; exit 2; }
for d in "$1" "$2"; do
    [[ -d $d ]] || { echo "error: not a directory: $d" >&2; exit 1; }
done

names() {   # names DIR: every entry, hidden ones too, sorted
    ( shopt -s dotglob nullglob; cd "$1" && printf '%s\n' * | sort )
}

differ=0
while IFS= read -r f; do
    echo "only in $1: $f"; differ=1
done < <(comm -23 <(names "$1") <(names "$2"))   # < <(...): the loop runs in THIS shell
while IFS= read -r f; do
    echo "only in $2: $f"; differ=1
done < <(comm -13 <(names "$1") <(names "$2"))
echo "in both: $(comm -12 <(names "$1") <(names "$2") | wc -l)"
exit "$differ"                                   # differ survived the loops
SH

# 8 ---------------------------------------------------------------
cat > safe-count.sh <<'SH'
#!/usr/bin/env bash
# safe-count.sh FILE PATTERN - number of lines matching PATTERN
(( $# == 2 )) || { echo "usage: safe-count.sh FILE PATTERN" >&2; exit 2; }

# $? of a pipeline is wc's; grep's is in PIPESTATUS[0]. The $( ) runs in a
# subshell, so pass grep's status out as the subshell's exit status.
count=$(grep -e "$2" -- "$1" 2>/dev/null | wc -l; exit "${PIPESTATUS[0]}")
rc=$?
if (( rc > 1 )); then                    # grep: 0 = found, 1 = not found, 2 = error
    echo "error: cannot read $1" >&2
    exit 2
fi
echo "$count"
SH

# 9 ---------------------------------------------------------------
cat > runlog.sh <<'SH'
#!/usr/bin/env bash
# runlog.sh LOG COMMAND [ARGS...] - run COMMAND with all output appended to LOG
(( $# >= 2 )) || { echo "usage: runlog.sh LOG COMMAND [ARGS...]" >&2; exit 2; }
log=$1
shift
: >> "$log" 2>/dev/null || { echo "error: cannot write $log" >&2; exit 2; }

exec 3>&1                 # fd 3 = a copy of the terminal (the original stdout)
exec >>"$log" 2>&1        # from now on stdout and stderr go to the log

echo "=== start: $*"
"$@"
rc=$?
echo "=== end rc=$rc"

echo "$1 exited $rc (log: $log)" >&3
exec 3>&-                 # close fd 3
exit "$rc"
SH

# 10 --------------------------------------------------------------
cat > parallel.sh <<'SH'
#!/usr/bin/env bash
# parallel.sh HOST... - probe all hosts at the same time
(( $# > 0 )) || { echo "usage: parallel.sh HOST..." >&2; exit 2; }
here=$(dirname "$0")

pids=()
for h in "$@"; do
    "$here/probe.sh" "$h" &              # & = in the background
    pids+=("$!")                         # $! = its PID
done

up=0 i=0
for h in "$@"; do
    if wait "${pids[i]}"; then           # wait PID returns that job's exit status
        echo "$h up"
        up=$((up + 1))
    else
        echo "$h down"
    fi
    i=$((i + 1))
done
echo "$up/$# up"
(( up == $# ))
SH

# 11 --------------------------------------------------------------
cat > menu.sh <<'SH'
#!/usr/bin/env bash
# menu.sh - a small service menu
PS3="action? "                           # the select prompt (goes to stderr)
select action in start stop status quit; do
    case $action in
        quit) break ;;
        "")   echo "invalid choice" ;;     # number not in the list: $action is empty
        *)    echo "-> $action" ;;
    esac
done
echo bye                                 # after quit, or at end of input (Ctrl-D)
SH

# 12 --------------------------------------------------------------
cat > tree.sh <<'SH'
#!/usr/bin/env bash
# tree.sh DIR - recursive listing, two spaces per level
(( $# == 1 )) || { echo "usage: tree.sh DIR" >&2; exit 2; }
[[ -d $1 ]] || { echo "error: not a directory: $1" >&2; exit 1; }

walk() {   # walk DIR INDENT
    local dir=$1 indent=$2 entry name     # local: every call has its own copies
    for entry in "$dir"/*; do
        [[ -e $entry || -L $entry ]] || continue   # empty dir: the * stays literal
        name=${entry##*/}
        if [[ -L $entry ]]; then
            echo "$indent$name -> $(readlink "$entry")"
        elif [[ -d $entry ]]; then
            echo "$indent$name/"
            walk "$entry" "$indent  "      # the function calls itself one level deeper
        else
            echo "$indent$name"
        fi
    done
}
walk "${1%/}" ""
SH

# 13 --------------------------------------------------------------
cat > unlock.exp <<'EXP'
#!/usr/bin/expect -f
# unlock.exp USER PASS - log in to vault.sh and print only the token
if {[llength $argv] != 2} {
    puts stderr "usage: unlock.exp USER PASS"
    exit 2
}
set user [lindex $argv 0]
set pass [lindex $argv 1]
set timeout 10
log_user 0                               ;# don't show the dialogue

spawn [file dirname [info script]]/vault.sh
expect "Username: "
send "$user\r"
expect "Password: "
send "$pass\r"
expect {
    "Accept the terms"            { send "y\r"; exp_continue }
    -re {TOKEN=([^\r\n]+)\r?\n}   { puts "TOKEN=$expect_out(1,string)"; exit 0 }
    "Access denied"               { exit 1 }
    timeout                       { puts stderr "timeout"; exit 3 }
    eof                           { puts stderr "vault.sh ended unexpectedly"; exit 4 }
}
EXP

# 14 --------------------------------------------------------------
cat > tally.sh <<'SH'
#!/usr/bin/env bash
# tally.sh FILE - count lines and ERROR lines with while read
(( $# == 1 )) || { echo "usage: tally.sh FILE" >&2; exit 2; }
[[ -r $1 && -f $1 ]] || { echo "error: cannot read $1" >&2; exit 1; }
lines=0 errors=0
# `cat "$1" | while ...` runs the loop in a subshell: its counters vanish
# when the pipe ends. A redirection keeps the loop in this shell.
# `|| [[ -n $line ]]` also counts a last line without a newline.
while IFS= read -r line || [[ -n $line ]]; do
    lines=$((lines + 1))
    [[ $line == *ERROR* ]] && errors=$((errors + 1))
done < "$1"
echo "lines=$lines errors=$errors"
SH

# 15 --------------------------------------------------------------
cat > pathinfo.sh <<'SH'
#!/usr/bin/env bash
# pathinfo.sh PATH... - dir, name, base and extension of each path
(( $# >= 1 )) || { echo "usage: pathinfo.sh PATH..." >&2; exit 2; }
for p in "$@"; do
    p=${p%/}                          # docs/ → docs
    name=${p##*/}                     # longest "*/" from the left
    if [[ $p == */* ]]; then
        dir=${p%/*}                   # shortest "/*" from the right
        dir=${dir:-/}                 # /etc → "" → /
    else
        dir=.
    fi
    ext='' base=$name
    if [[ ${name:1} == *.* ]]; then   # a dot after the first character
        ext=${name##*.}
        base=${name%.*}
    fi
    echo "dir=$dir name=$name base=$base ext=$ext"
done
SH

# 16 --------------------------------------------------------------
cat > svc.sh <<'SH'
#!/usr/bin/env bash
# svc.sh NAME - start command for a service configured by NAME_* env variables
[[ $# == 1 && $1 =~ ^[a-z][a-z0-9-]*$ ]] || { echo "usage: svc.sh NAME" >&2; exit 2; }
name=$1
prefix=${name^^}                      # web-api → WEB-API
prefix=${prefix//-/_}_                # → WEB_API_

var=${prefix}IMAGE
[[ -n ${!var} ]] || { echo "error: $var is not set" >&2; exit 1; }
image=${!var}                         # ${!var}: the value of the variable named in var
var=${prefix}PORT;    port=${!var:-8080}
var=${prefix}WORKERS; workers=${!var:-2}
var=${prefix}DEBUG;   debug=${!var:+ --debug}
var=${prefix}TOKEN;   token=${!var}

echo "run $name image=$image port=$port workers=$workers$debug${token:+ token=${token:0:4}****}"
SH

chmod 755 ./*.sh unlock.exp
./topusers.sh auth.log; ./table.sh hosts.csv; ./mkconf.sh shop 8080 prod; ./url.sh https://example.com:8443/api
./count.sh logs-tree; ./app.sh; ./diffdirs.sh release-1.0 release-1.1; ./safe-count.sh auth.log failed
./runlog.sh run.log ls -l; cat run.log; ./parallel.sh web01 db-down; printf '1\n4\n' | ./menu.sh; ./tree.sh site
rm -f .vault-seen; ./unlock.exp deploy hunter2
./pathinfo.sh /var/log/nginx/access.log.1 backup.tar.gz ~/.bashrc docs/ /etc
WEB_API_IMAGE=shop:1.4 WEB_API_DEBUG=1 WEB_API_TOKEN=s3cr3tvalue ./svc.sh web-api
```
