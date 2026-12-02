# Solution: bash basics

One possible version of each script. Each one is written to be read:
argument checks first, then the logic.

```bash
cd ~/practice/e26

# 1 ---------------------------------------------------------------
cat > what.sh <<'SH'
#!/usr/bin/env bash
# what.sh PATH - what kind of thing is PATH?
(( $# == 1 )) || { echo "usage: what.sh PATH" >&2; exit 2; }
p=$1

if [[ -L $p ]]; then            # first: -e/-f/-d follow symlinks
    echo symlink
elif [[ ! -e $p ]]; then
    echo missing
elif [[ -d $p ]]; then
    echo directory
elif [[ -f $p ]]; then
    if [[ ! -s $p ]]; then
        echo "empty file"
    elif [[ -x $p ]]; then
        echo "executable file"
    else
        echo file
    fi
else
    echo other                  # character/block device, socket, fifo
fi
SH

# 2 ---------------------------------------------------------------
cat > compare.sh <<'SH'
#!/usr/bin/env bash
# compare.sh A B - compare two integers
(( $# == 2 )) || { echo "usage: compare.sh A B" >&2; exit 2; }
for n in "$1" "$2"; do
    [[ $n =~ ^-?[0-9]+$ ]] || { echo "error: not a number: $n" >&2; exit 2; }
done

if (( $1 < $2 )); then          # (( )) compares numbers; [[ $1 < $2 ]] would compare text
    echo "$1 < $2"
elif [[ $1 -gt $2 ]]; then      # the same thing with a test flag
    echo "$1 > $2"
else
    echo "$1 = $2"
fi
SH

# 3 ---------------------------------------------------------------
cat > kind.sh <<'SH'
#!/usr/bin/env bash
# kind.sh NAME... - classify file names by pattern
(( $# > 0 )) || { echo "usage: kind.sh NAME..." >&2; exit 2; }
for name in "$@"; do
    case $name in
        .*)                               type=hidden ;;
        *.log | *.log.[0-9]*)             type=log ;;
        *.tar.gz | *.tgz | *.tar.xz | *.zip) type=archive ;;
        *.conf | *.cfg | *.ini | *.yaml | *.yml) type=config ;;
        *)                                type=other ;;
    esac
    echo "$name: $type"
done
SH

# 4 ---------------------------------------------------------------
cat > checkpw.sh <<'SH'
#!/usr/bin/env bash
# checkpw.sh PASSWORD - report every rule the password breaks
(( $# == 1 )) || { echo "usage: checkpw.sh PASSWORD" >&2; exit 2; }
pw=$1

if [[ -z $pw ]]; then
    echo empty
    exit 1
fi

bad=0
if (( ${#pw} < 8 ));         then echo "too short";        bad=1; fi
if [[ ! $pw =~ [0-9] ]];     then echo "no digit";         bad=1; fi
if [[ ! $pw =~ [A-Z] ]];     then echo "no uppercase";     bad=1; fi
if [[ ! $pw =~ [a-z] ]];     then echo "no lowercase";     bad=1; fi
if [[ $pw == *" "* ]];       then echo "contains a space"; bad=1; fi

if (( bad )); then
    exit 1
fi
echo ok
SH

# 5 ---------------------------------------------------------------
cat > countdown.sh <<'SH'
#!/usr/bin/env bash
# countdown.sh N - N .. 1, then liftoff
if (( $# != 1 )) || [[ ! $1 =~ ^[0-9]+$ ]] || (( $1 == 0 )); then
    echo "usage: countdown.sh N   (N > 0)" >&2
    exit 2
fi
n=$1
while (( n > 0 )); do
    echo "$n"
    n=$((n - 1))
done
echo liftoff
SH

# 6 ---------------------------------------------------------------
cat > fizzbuzz.sh <<'SH'
#!/usr/bin/env bash
# fizzbuzz.sh N
[[ $# == 1 && $1 =~ ^[0-9]+$ ]] || { echo "usage: fizzbuzz.sh N" >&2; exit 2; }
for ((i = 1; i <= $1; i++)); do
    if ((i % 15 == 0)); then
        echo FizzBuzz
    elif ((i % 3 == 0)); then
        echo Fizz
    elif ((i % 5 == 0)); then
        echo Buzz
    else
        echo "$i"
    fi
done
SH

# 7 ---------------------------------------------------------------
cat > sizes.sh <<'SH'
#!/usr/bin/env bash
# sizes.sh DIR - NAME SIZE for the regular files in DIR
(( $# == 1 )) || { echo "usage: sizes.sh DIR" >&2; exit 2; }
dir=$1
[[ -d $dir ]] || { echo "error: not a directory: $dir" >&2; exit 1; }

count=0
for f in "$dir"/*; do
    [[ -f $f && ! -L $f ]] || continue      # skip dirs, symlinks, and the literal '*' of an empty dir
    echo "${f##*/} $(stat -c %s "$f")"
    count=$((count + 1))
done
if (( count == 0 )); then
    echo "no files"
fi
SH

# 8 ---------------------------------------------------------------
cat > hosts.sh <<'SH'
#!/usr/bin/env bash
# hosts.sh FILE - HOST:PORT for each inventory line
(( $# == 1 )) || { echo "usage: hosts.sh FILE" >&2; exit 2; }
[[ -r $1 ]] || { echo "error: cannot read $1" >&2; exit 1; }

while read -r host port || [[ -n $host ]]; do   # || ...: last line without a newline
    [[ -z $host || $host == \#* ]] && continue  # blank or comment (read already removed the indentation)
    [[ $host == END ]] && break
    echo "$host:${port:-22}"
done < "$1"
SH

# 9 ---------------------------------------------------------------
cat > retry.sh <<'SH'
#!/usr/bin/env bash
# retry.sh N COMMAND [ARGS...] - run COMMAND until it succeeds, at most N times
if (( $# < 2 )) || [[ ! $1 =~ ^[0-9]+$ ]]; then
    echo "usage: retry.sh N COMMAND [ARGS...]" >&2
    exit 2
fi
max=$1
shift                     # now "$@" is the command and its arguments
k=1
echo "attempt $k"
until "$@"; do
    if (( k >= max )); then
        echo "giving up after $max"
        exit 1
    fi
    k=$((k + 1))
    echo "attempt $k"
done
echo "ok after $k"
SH

# 10 --------------------------------------------------------------
cat > stats.sh <<'SH'
#!/usr/bin/env bash
# stats.sh NUMBER... - count, sum, min, max and integer average

sum() {
    local total=0 x
    for x in "$@"; do
        total=$((total + x))
    done
    echo "$total"
}

min() {
    local m=$1 x
    for x in "$@"; do
        (( x < m )) && m=$x
    done
    echo "$m"
}

max() {
    local m=$1 x
    for x in "$@"; do
        (( x > m )) && m=$x
    done
    echo "$m"
}

(( $# > 0 )) || { echo "usage: stats.sh NUMBER..." >&2; exit 2; }
total=$(sum "$@")
echo "count=$# sum=$total min=$(min "$@") max=$(max "$@") avg=$((total / $#))"
SH

# 11 --------------------------------------------------------------
cat > sync.sh <<'SH'
#!/usr/bin/env bash
# sync.sh SRC DST - copy only when DST is missing or older
(( $# == 2 )) || { echo "usage: sync.sh SRC DST" >&2; exit 2; }
src=$1 dst=$2
[[ -f $src ]] || { echo "error: no such file: $src" >&2; exit 1; }
if [[ ! -e $dst || $src -nt $dst ]]; then
    cp -- "$src" "$dst" && echo copied
else
    echo "up to date"
fi
SH

# 12 --------------------------------------------------------------
cat > ask.sh <<'SH'
#!/usr/bin/env bash
# ask.sh - y/N question with a 3-second timeout
# read fails on timeout and at end of input: answer stays empty → no
read -r -t 3 -p "Continue? [y/N] " answer || answer=""
case $answer in
    [yY]) echo yes ;;
    *)    echo no ;;
esac
SH

chmod 755 ./*.sh
./what.sh /etc; ./compare.sh 3 10; ./kind.sh app.log .bashrc; ./checkpw.sh abc
./countdown.sh 3; ./fizzbuzz.sh 5; ./sizes.sh data; ./hosts.sh hosts.txt
rm -f .flaky; ./retry.sh 5 ./flaky.sh 3; rm -f .flaky; ./stats.sh 4 8 15 16 23 42
```
