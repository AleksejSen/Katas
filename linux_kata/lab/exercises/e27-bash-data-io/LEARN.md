# Learn: bash data, expansion and I/O

e26 covered the control flow: `if`, tests, `case`, loops, functions. This
guide covers what scripts do with **data** and **output**: arrays and maps,
`printf`, here-documents, the full set of expansions, globbing options,
subshells and the environment, file descriptors, background jobs, signals,
menus, recursion, and `expect` for programs that want a keyboard. e28 then
builds admin tools with all of it.

---

## 1. Indexed arrays

A normal variable holds one string. An **array** holds a numbered list of
strings, and is the only safe way to keep a list of file names (which may
contain spaces).

```bash
servers=(web01 web02 "db 01")     # create (spaces separate elements; quote to keep one)
echo "${servers[0]}"              # web01        first element (index 0)
echo "${servers[-1]}"             # db 01        last element
echo "${#servers[@]}"             # 3            number of elements
echo "${!servers[@]}"             # 0 1 2        the indexes
servers+=(cache01)                # append one or more
servers[10]=lb01                  # arrays may have holes: indexes 4..9 don't exist
unset 'servers[1]'                # delete one element (quotes: [1] is a glob otherwise)
echo "${servers[@]:1:2}"          # slice: 2 elements starting at position 1
empty=()                          # an empty array

for s in "${servers[@]}"; do      # loop: ALWAYS "${a[@]}" with the quotes
    echo "[$s]"
done
```

| Form | Gives |
|---|---|
| `"${a[@]}"` | every element as a **separate word** (like `"$@"`): use this |
| `"${a[*]}"` | all elements joined into **one** string, separated by the first character of `IFS` |
| `${a[@]}` unquoted | split again on spaces, globbed: **wrong** for names with spaces |
| `$a` | just `${a[0]}`: a common mistake |

```bash
joined=$(IFS=,; echo "${servers[*]}")      # join with commas (IFS changed only in the $( ) subshell)
printf '%s\n' "${servers[@]}"              # one element per line
printf '%s\n' "${servers[@]}" | sort       # sort (bash has no sort for arrays)
```

**Filling an array from a command or file:**

```bash
mapfile -t lines < /etc/hostname           # one element per line (-t drops the newline)
mapfile -t users < <(cut -d: -f1 /etc/passwd)
read -ra parts <<< "a b  c"                # split a string on whitespace → (a b c)
IFS=: read -ra dirs <<< "$PATH"            # split on another character
files=(/var/log/*.log)                     # a glob straight into an array: safe with spaces
```

Don't do `arr=($(cmd))`: the output is split on **any** whitespace and
globbed. Use `mapfile` or `read -a`.

**Arrays and functions.** You can't pass an array as one argument. Pass
its elements instead (they become `"$@"`), or pass its **name** and use a
nameref:

```bash
total() { local sum=0 x; for x in "$@"; do sum=$((sum + x)); done; echo "$sum"; }
nums=(4 8 15)
total "${nums[@]}"                 # 27

add_host() {                       # add_host ARRAYNAME HOST
    local -n list=$1               # nameref: "list" IS the caller's array
    list+=("$2")
}
add_host servers new01             # modifies servers
```

## 2. Associative arrays (maps)

Keys are strings instead of numbers. Must be declared with `declare -A`
(inside a function, `local -A`).

```bash
declare -A port=([web]=80 [db]=5432)
port[cache]=6379                    # add or change
echo "${port[db]}"                  # 5432
echo "${#port[@]}"                  # 3        number of keys
echo "${!port[@]}"                  # the keys, in NO particular order
[[ -v port[ssh] ]] || echo "no ssh" # does a key exist?
unset 'port[web]'

for k in "${!port[@]}"; do          # sorted output: print, then sort
    printf '%-6s %5d\n' "$k" "${port[$k]}"
done | sort

declare -A count=()                 # counting: the classic use
while read -r user _; do
    count[$user]=$(( ${count[$user]:-0} + 1 ))
done < access.log
```

(`awk '{c[$1]++} END {for (u in c) print u, c[u]}'` does the same in one
line. Use bash maps when the rest of the script is bash anyway.)

## 3. `printf`: formatted output

`echo` is fine for plain text. For anything formatted use `printf`: it
behaves the same everywhere, does columns and numbers, and never treats
your data as options (`echo "$x"` breaks when `x` is `-n`).

```bash
printf 'Hello %s, you are %d\n' "$name" "$age"   # \n is NOT added automatically
printf '%-10s|%5s|\n' left right                 # left|right-aligned in a width:  left      |right|
printf '%05d\n' 42                               # 00042   zero-padded
printf '%.2f\n' 3.14159                          # 3.14    (input may have decimals)
printf '%x %o\n' 255 8                           # ff 10   hex, octal
printf '%5.1f%%\n' 93.456                        # " 93.5%"  (%% = a literal %)
printf '%s\n' a b c                              # the format repeats for extra arguments: 3 lines
printf '%s=%s\n' k1 v1 k2 v2                     # k1=v1 / k2=v2
printf -v line '%-8s%s' "$a" "$b"                # -v: into a variable instead of stdout
printf '%q\n' "it's a \$test"                    # shell-quoted: safe to paste into a command
printf '%(%F %T)T\n' -1                          # the current date/time, no `date` process
printf '%*s\n' 20 '' | tr ' ' -                  # a line of 20 dashes
```

| Spec | Meaning |
|---|---|
| `%s` `%d` `%f` | string, integer, decimal number |
| `%10s` / `%-10s` | right / left aligned in 10 characters |
| `%05d` | pad with zeros |
| `%.2f` | 2 decimals |
| `%b` | string with `\n`, `\t` escapes interpreted |
| `%%` | a literal `%` |

Put the **format** in single quotes and the **data** in arguments. Never
`printf "$var"`: a `%` in the data breaks it (shellcheck SC2059).

## 4. Here-documents and here-strings

A **here-document** feeds several lines of text to a command's stdin. Use
it to generate configs, emails, SQL, usage text:

```bash
cat <<EOF                       # EOF is just a marker; any word works
Host:   $(hostname)             # $var, $(cmd) and $((...)) are expanded
User:   $USER
Cost:   \$5                     # \$ = a literal dollar sign
EOF

cat <<'EOF'                     # quoted marker: NOTHING is expanded (scripts in scripts)
echo "$HOME is not expanded here"
EOF

	cat <<-EOF                    # <<- strips leading TABS (not spaces): indent in functions
	indented with tabs in the source
	EOF

cat > /etc/app.conf <<EOF       # to a file
port=$port
EOF
sudo tee /etc/app.conf > /dev/null <<EOF   # to a root-owned file (sudo cat > ... doesn't work)
port=$port
EOF
ssh web01 'bash -s' <<'EOF'     # run a local block of commands on another host
uptime; df -h /
EOF
```

The end marker must be **alone on its line**, with no spaces around it
(with `<<-`, leading tabs are allowed).

A **here-string** `<<<` feeds one string as stdin, with no `echo |` and no subshell:

```bash
read -r first rest <<< "$line"
bc <<< "scale=2; 10/3"
grep -c error <<< "$output"
```

## 5. Parameter expansion: the full set

e26 had `${var:-default}`, `${#var}`, `#`/`%` trimming, `/` replacement
and case changes. The rest:

| Form | Result |
|---|---|
| `${v:-word}` | `word` if v is unset or empty (v is unchanged) |
| `${v-word}` | `word` only if v is **unset** (empty stays empty) |
| `${v:=word}` | like `:-`, and also **assigns** it: `: "${PORT:=8080}"` |
| `${v:?message}` | if unset or empty: print message, **exit** the script (status 1) |
| `${v:+word}` | `word` if v **is** set and not empty, otherwise nothing: `${debug:+--verbose}` |
| `${v:2}` / `${v:2:3}` | substring from position 2 / 3 characters from position 2 |
| `${v: -3}` | the last 3 characters (the space matters: `:-` is a default) |
| `${v/#pre/new}` `${v/%suf/new}` | replace only at the start / end |
| `${v^}` `${v,}` | first character upper / lower case |
| `${!name}` | **indirection**: the value of the variable whose name is in `name` |
| `${!prefix*}` | the names of all variables starting with prefix |
| `${v@Q}` | the value quoted for re-use as input |

```bash
name=${1:?usage: script.sh NAME}       # the shortest argument check there is
: "${LOG_DIR:=/var/log/app}"           # set a default for an env variable (":" does nothing)
curl ${token:+-H "Authorization: $token"} "$url"   # add options only when set (careful with quoting)
ver=v2.14.3; echo "${ver:1}"           # 2.14.3
var=HOME; echo "${!var}"               # /home/student
```

**Regex capture groups: `BASH_REMATCH`.** After a successful `[[ $s =~ $re ]]`,
`${BASH_REMATCH[0]}` is the whole match and `${BASH_REMATCH[1]}`... the
groups in parentheses, numbered by their `(`:

```bash
re='^([a-z]+)-([0-9]+)\.log$'           # put the regex in a variable: no quoting trouble
if [[ $f =~ $re ]]; then
    echo "app=${BASH_REMATCH[1]} num=${BASH_REMATCH[2]}"
fi
```

Don't quote the right side (`=~ "$re"` matches the text literally).

## 6. Brace expansion and globbing options

**Brace expansion** generates words. It happens first and doesn't look at
files at all:

```bash
echo {a,b,c}.txt          # a.txt b.txt c.txt
echo {1..5} {05..10}      # 1 2 3 4 5   05 06 07 08 09 10 (zero-padded)
echo {a..e} {0..20..5}    # a b c d e   0 5 10 15 20 (step)
mkdir -p app/{src,tests,docs/{api,user}}
cp nginx.conf{,.bak}      # = cp nginx.conf nginx.conf.bak
mv file.{txt,md}          # rename the extension
```

Variables don't work inside: `{1..$n}` stays literal. Use `seq 1 "$n"` or
`for ((i = 1; i <= n; i++))`.

**Globs** match existing file names: `*` any string, `?` one character,
`[abc]`, `[!abc]`, `[0-9]`. Options change how they behave (`shopt -s NAME`
to turn on, `-u` off):

| Option | Effect |
|---|---|
| `nullglob` | a glob that matches nothing becomes **nothing** (default: it stays as the literal `*.log`) |
| `failglob` | a glob that matches nothing is an **error** |
| `dotglob` | `*` also matches hidden files |
| `globstar` | `**` matches any depth: `**/*.log` = every .log below here |
| `nocaseglob` | case-insensitive |
| `extglob` | extended patterns, below |

| extglob pattern | Matches |
|---|---|
| `!(*.log)` | everything **except** `*.log` |
| `@(a\|b)` | exactly one of the patterns |
| `?(x)` `*(x)` `+(x)` | zero or one / zero or more / one or more of the pattern |

```bash
shopt -s nullglob globstar extglob     # on its own line, BEFORE the lines that use them
logs=(**/*.log);  echo "${#logs[@]} logs"
rm -- !(*.conf|*.key)                  # delete all but configs and keys (careful!)
[[ $f == +([0-9]).log ]]               # extglob patterns also work in [[ == ]] and case
```

Globs are not regexes: `*` in a glob is `.*` in a regex. Without
`nullglob`, guard loops with `[[ -e $f ]] || continue` (e26).

## 7. Subshells, the environment, `source`

Every command you run is a **child process**. A child gets a **copy** of
the exported variables and can never change its parent's variables or
current directory.

```bash
APP=1                    # a shell variable: only this shell
export APP               # now an environment variable: children see it
export PORT=8080         # both in one line
LEVEL=debug ./child.sh   # set for that ONE command only
env                      # list the environment; env -i cmd = run with an empty one
declare -p APP           # show a variable and its attributes (-x = exported)
```

A script runs in a **new** process, so `./set-vars.sh` can't set variables in
your shell. To run a file **in the current shell** use `source` (or `.`).
That is how `~/.bashrc`, `/etc/os-release` and libraries work:

```bash
source ./lib.sh                       # functions and variables now exist here
. /etc/os-release; echo "$PRETTY_NAME"

# in a script: find files next to the script, whatever the current directory is
here=$(dirname "$(realpath "${BASH_SOURCE[0]}")")
source "$here/lib.sh"
```

A **library** is a file of functions with no top-level actions. It can
guard against being run instead of sourced:

```bash
[[ ${BASH_SOURCE[0]} == "$0" ]] && { echo "source me, don't run me" >&2; exit 1; }
```

Functions you want at the prompt go in `~/.bashrc`. It is read by every
interactive shell; `~/.bash_profile` (or `~/.profile`) is read by **login**
shells, and usually sources `~/.bashrc`. Scripts read neither.

**Subshells**, `( ... )` versus `{ ...; }`:

```bash
( cd /tmp && tar czf x.tgz data )   # ( ) = a subshell: cd and variables don't leak out
{ echo a; echo b; } > out.txt       # { } = a group in THIS shell (note the ; and spaces)
```

Things that silently run in a subshell: `( )`, `$( )`, **every part of a
pipeline**, and `&` jobs. That's why this loses its count (e26):

```bash
n=0; cat f | while read -r l; do n=$((n+1)); done; echo $n   # 0
n=0; while read -r l; do n=$((n+1)); done < f;     echo $n   # right
n=0; while read -r l; do n=$((n+1)); done < <(cmd); echo $n  # right, from a command
```

## 8. Command substitution and process substitution

```bash
now=$(date +%s)                     # output of a command as a string
files=$(ls "$(dirname "$0")")       # nests without escaping; quote both levels
lines=$(< file.txt)                 # read a file (no cat process)
```

`$( )` strips **all trailing newlines** and runs in a subshell. The old
backtick form `` `cmd` `` does the same but nests badly. Don't use it.

**Process substitution** `<(cmd)` turns a command's output into a file
name, for commands that want **files**, not stdin:

```bash
diff <(sort a.txt) <(sort b.txt)
comm -13 <(ls dir1) <(ls dir2)                # names only in dir2
diff <(ssh web01 cat /etc/nginx/nginx.conf) <(ssh web02 cat /etc/nginx/nginx.conf)
while read -r u; do ...; done < <(getent passwd)   # read a command's output in THIS shell
cmd | tee >(gzip > out.gz) > /dev/null         # >(cmd): a file that feeds a command
```

## 9. Loops and their output

From the book's loop chapter, details e26 left out:

```bash
for f in $(ls *.txt)           # WRONG: breaks on spaces. Use: for f in *.txt
IFS=$'\n'; for l in $(cat f)   # works for lines, but globs and changes IFS: prefer while read

for host in web01 web02; do    # nested loops: break 2 / continue 2 leave the outer one too
    for port in 80 443; do
        nc -z -w1 "$host" "$port" || { echo "$host down"; continue 2; }
    done
done

for u in alice bob; do         # redirect the WHOLE loop once, not every echo
    echo "user $u"
done > users.txt               # also: done | sort, done >> log, done 2>&1 | tee x

while IFS=: read -r user _ uid _ _ home shell; do    # IFS for one read: split on ":"
    (( uid >= 1000 )) && echo "$user $home"
done < /etc/passwd
```

## 10. File descriptors and `exec`

Every process has numbered **file descriptors** (fds): `0` stdin, `1`
stdout, `2` stderr. Redirections on one command change them for that
command only. **`exec` with only redirections** changes them **for the rest
of the script**:

```bash
exec > /var/log/myscript.log 2>&1      # from here on, all output goes to the log
exec >> "$log" 2>&1                    # the same, appending
exec > >(tee -a "$log") 2>&1           # to the log AND the terminal
exec < input.txt                       # stdin now comes from a file (read reads from it)
```

You can open **your own fds** (3–9 are free to use):

```bash
exec 3> report.txt                     # open fd 3 for writing
echo "line 1" >&3                      # write to it, as often as you like
exec 3>&-                              # close it

exec 4< hosts.txt                      # open fd 4 for reading
read -r first <&4                      # or: read -r -u 4 first
exec 4<&-

exec 3>&1                              # fd 3 = a copy of the current stdout (the terminal)
exec > log.txt                         # stdout → log
echo "visible on the terminal" >&3     # but fd 3 still goes to the terminal
exec 1>&3 3>&-                         # restore stdout, close the copy

exec 5<> /dev/tcp/example.com/80       # read+write: bash's built-in TCP client
printf 'HEAD / HTTP/1.0\r\n\r\n' >&5; head -1 <&5

ls -l /proc/$$/fd                      # which fds this shell has open, and to what
lsof -p $$                             # the same with lsof
```

**Discarding output.** `/dev/null` swallows everything written to it, and
reading from it gives an immediate end of file:

```bash
cmd > /dev/null              # no stdout
cmd 2> /dev/null             # no error messages
cmd &> /dev/null             # neither (bash; = > /dev/null 2>&1)
: > big.log                  # empty a file without deleting it (open handles stay valid)
cmd < /dev/null              # make sure cmd can't wait for keyboard input
```

The order matters: `> f 2>&1` = both to f; `2>&1 > f` = stderr to the
**old** stdout (the terminal), stdout to f.

## 11. Exit status of pipes and lists

```bash
grep x file | sort | head
echo $?                          # status of the LAST command (head) only
echo "${PIPESTATUS[@]}"          # every command's status: e.g. "1 0 0"
                                 # (read it IMMEDIATELY: the next command overwrites it)
set -o pipefail                  # $? = the last NON-zero status in the pipeline (e28)

! grep -q root /etc/passwd       # ! inverts the status
cmd1 && cmd2 || cmd3             # NOT if/else: cmd3 also runs when cmd2 fails
```

Inside `$( )`, the pipeline runs in a subshell: its `PIPESTATUS` is gone
afterwards. Pass the status you need out as the subshell's exit status:

```bash
count=$(grep -e "$p" -- "$f" | wc -l; exit "${PIPESTATUS[0]}")
rc=$?                             # grep's status; count = wc's output
```

## 12. Background jobs, `wait` and signals

```bash
long_task &                        # run in the background, continue immediately
pid=$!                             # its PID
wait "$pid"; echo "status $?"      # wait for it; $? = ITS exit status
wait                               # wait for all background jobs (status of none)
wait -n                            # wait for the next one to finish (bash 4.3+)

for h in "${hosts[@]}"; do         # parallel: start all, then collect
    check "$h" > "out.$h" &
    pids+=("$!")
done
for p in "${pids[@]}"; do wait "$p" || failed=$((failed + 1)); done

jobs                               # background jobs of this shell (e00: fg, bg, Ctrl-Z)
nohup ./backup.sh > backup.log 2>&1 &   # keeps running after you log out (or: setsid, tmux, systemd-run)
disown %1                          # detach a job that is already running
```

Limit parallelism by waiting with `wait -n` once N jobs are running, or
use `xargs -P N` (e06).

**Signals.** `kill -l` lists them. The ones scripts care about:

| Signal | Number | Sent by | Can be trapped? |
|---|---|---|---|
| `SIGHUP` | 1 | the terminal closing | yes |
| `SIGINT` | 2 | Ctrl-C | yes |
| `SIGQUIT` | 3 | Ctrl-\\ | yes |
| `SIGKILL` | 9 | `kill -9` | **no** |
| `SIGTERM` | 15 | `kill` (the default), systemd stop | yes |
| `SIGSTOP` / `SIGTSTP` | 19 / 20 | `kill -STOP` / Ctrl-Z | STOP no, TSTP yes |
| `SIGCONT` | 18 | `fg`, `bg`, `kill -CONT` | yes |

```bash
trap 'echo "interrupted"; exit 130' INT TERM   # run code when the signal arrives
trap 'rm -f "$tmp"' EXIT                       # on any exit (e28 explains this one)
trap '' INT                                    # IGNORE Ctrl-C (e.g. during a critical step)
trap - INT                                     # back to the default behaviour
trap -p                                        # show the traps that are set
kill -TERM "$pid"; kill -0 "$pid" && echo "still alive"   # -0: just test if it exists
```

**Later, once:** `at` runs a command at a given time (cron is for repeating
schedules):

```bash
echo "/usr/local/bin/report.sh" | at 03:00        # or: at now + 2 hours, at 9am tomorrow
atq                                               # queued jobs
atrm 3                                            # remove job 3
```

## 13. Interactive input: `read` options and `select`

```bash
read -r -n 1 -p "Continue? [y/n] " a; echo   # one key, no Enter needed
read -r -t 5 a || a=default                  # time-out
read -r -s -p "Password: " pw; echo          # no echo
read -r -a words -p "Words: "                # into an array
read -r -d '' text < file                    # up to a NUL = the whole file (status 1 at the end!)
```

**`select`** builds a numbered menu from a list. It prints the menu and the
`PS3` prompt to stderr, reads a number, and sets the variable to the chosen
**word** (empty if the number isn't in the list; the raw input is in
`$REPLY`). It loops until `break` or end of input:

```bash
PS3="Choose: "
select env in dev test prod quit; do
    case $env in
        quit) break ;;
        "")   echo "invalid: $REPLY" ;;
        *)    echo "deploying to $env"; break ;;
    esac
done
```

## 14. Recursion

A function may call itself. Each call has its **own `local` variables**,
which is what makes it work. Without `local`, the inner call overwrites
the outer call's variables.

```bash
factorial() {
    local n=$1
    if (( n <= 1 )); then echo 1; return; fi
    echo $(( n * $(factorial $((n - 1))) ))
}
factorial 5          # 120

walk() {             # visit a directory tree
    local entry
    for entry in "$1"/*; do
        echo "$entry"
        [[ -d $entry && ! -L $entry ]] && walk "$entry"   # don't follow symlinks: loops!
    done
}
```

In practice `find` does tree walks better. Recursion is for when the
structure is a tree and you need your own logic at each level.

## 15. `expect`: driving interactive programs

Some programs insist on a terminal: they prompt, read the password from
the keyboard and ignore stdin. `expect` runs them in a pseudo-terminal
and answers the prompts. Its scripts are written in Tcl:

```tcl
#!/usr/bin/expect -f
set user [lindex $argv 0]          ;# arguments: $argv (a list), $argc
set timeout 10                     ;# seconds to wait for each pattern (-1 = forever)
log_user 0                         ;# don't echo the dialogue to stdout

spawn ssh $user@host               ;# start the program
expect "password:"                 ;# wait until this text appears
send "$env(PASS)\r"                ;# type an answer (\r = Enter). Better: keys, not passwords
expect {
    "yes/no"      { send "yes\r"; exp_continue }   ;# optional question: answer, keep waiting
    -re {\$ $}    { send "uptime\r" }              ;# -re: a regex
    "denied"      { exit 1 }
    timeout       { puts stderr "timeout"; exit 2 }
    eof           { exit 3 }                       ;# the program ended
}
expect -re {load average: ([0-9.]+)}
puts "load: $expect_out(1,string)"  ;# regex groups → expect_out(N,string)
interact                            ;# hand the session over to the human
```

- `autoexpect cmd` records you running cmd and writes an expect script
  (`script.exp`) to edit.
- Before reaching for expect, look for a non-interactive way. Most tools
  have one: `ssh` keys, `sudo -S` / `NOPASSWD`, `passwd --stdin` or
  `chpasswd`, `apt-get -y`, `yes | cmd`, `ssh-keygen -N ''`, API tokens.
  expect is the last resort.
- Python has the same thing as a library (`pexpect`).

## 16. Odds and ends from the book

```bash
getconf ARG_MAX                 # max length of a command line (why xargs exists)
who; mesg y                     # who is logged in; allow messages to your terminal
write alice pts/1               # type a message to a user's terminal, Ctrl-D to send
wall "reboot in 5 minutes"      # message to every terminal
echo $RANDOM                    # random number 0..32767: $((RANDOM % 6 + 1))
SECONDS=0; ...; echo "took $SECONDS s"    # built-in stopwatch
```

## Cheat sheet

| Want | Use |
|---|---|
| list of names | `a=(x "y z")`, `"${a[@]}"`, `${#a[@]}`, `a+=(w)` |
| command output → array | `mapfile -t a < <(cmd)` |
| string → array | `read -ra a <<< "$s"`, `IFS=, read -ra a <<< "$csv"` |
| join array | `(IFS=,; echo "${a[*]}")` |
| map / counting | `declare -A m; m[$k]=$(( ${m[$k]:-0} + 1 ))`, keys `"${!m[@]}"` |
| columns | `printf '%-10s %5d\n' "$name" "$n"` |
| multi-line text | `cat <<EOF` (expanded), `<<'EOF'` (literal), `<<-EOF` (tabs) |
| one string as stdin | `cmd <<< "$s"` |
| required argument | `x=${1:?usage: ...}` |
| default + assign | `: "${X:=default}"` |
| option only if set | `${v:+--flag}` |
| substring / last chars | `${s:0:3}`, `${s: -3}` |
| regex groups | `[[ $s =~ $re ]] && echo "${BASH_REMATCH[1]}"` |
| many names | `{a,b}`, `{1..10}`, `{01..12}`, `f{,.bak}` |
| recursive / empty / except | `shopt -s globstar nullglob extglob`: `**/*.log`, `!(*.log)` |
| child sees variable | `export X=1`, or `X=1 cmd` for one command |
| run file in this shell | `source file` / `. file` |
| no leaking cd | `( cd dir && ... )` |
| command output as a file | `diff <(cmd1) <(cmd2)` |
| loop over command output, keep variables | `while read ...; done < <(cmd)` |
| all script output to a log | `exec >> "$log" 2>&1` |
| own fd | `exec 3> f; echo >&3; exec 3>&-` |
| status inside a pipeline | `"${PIPESTATUS[@]}"`, `set -o pipefail` |
| parallel | `cmd & pids+=($!)`, then `wait "$pid"` |
| signals | `trap '...' INT TERM`, `trap '' INT`, `trap - INT` |
| once, later | `echo cmd \| at 03:00`, `atq`, `atrm` |
| menu | `select x in a b c; do ...; done` |
| interactive program | `expect`: `spawn`, `expect`, `send`, `exp_continue` |
