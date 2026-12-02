# Solution: conditionals

```bash
# q1.sh
if (( $1 > 0 )); then
    echo Positive
elif (( $1 < 0 )); then
    echo Negative
else
    echo Zero
fi

# q2.sh
if [[ -e $1 ]]; then echo exists; else echo missing; fi

# q3.sh
if [[ $1 == "$2" ]]; then echo equal; else echo different; fi

# q4.sh
a=$1 b=$2
if (( a > b )); then
    echo "$a is greater than $b"
elif (( a < b )); then
    echo "$a is less than $b"
else
    echo "$a equals $b"
fi

# q5.sh
if [[ -f $1 && -r $1 ]]; then echo readable; else echo "not readable"; fi

# q6.sh
case ${1,,} in
    y|yes) echo Yes ;;
    n|no)  echo No ;;
    *)     echo "Invalid input"; exit 2 ;;
esac

# q7.sh
if (( $1 >= 10 && $1 <= 20 )); then echo "In range"; else echo "Out of range"; fi

# q8.sh
if [[ -L $1 ]]; then
    echo symlink
elif [[ -d $1 ]]; then
    echo directory
elif [[ -f $1 && ! -s $1 ]]; then
    echo "empty file"
elif [[ -f $1 ]]; then
    echo file
else
    echo other
fi

# q9.sh
if [[ ! -d $1 ]]; then
    echo "no such directory"
elif [[ -w $1 ]]; then
    echo writable
else
    echo read-only
fi

# q10.sh
if [[ -z $1 ]]; then
    echo "usage: q10.sh FILE"
    exit 1
fi
if [[ $1 =~ ^backup-[0-9]{4}-[0-9]{2}-[0-9]{2}\.tar\.gz$ ]]; then
    echo backup
    exit
fi
case $1 in
    *.sh)        echo script ;;
    *.log|*.txt) echo text ;;
    *)           echo unknown ;;
esac
```

## Why

- `if` runs a **command** and looks at its exit status. `[[ ]]`, `[ ]` and
  `(( ))` are just commands that exit 0 (true) or 1 (false).
- In q4, `[[ 10 > 9 ]]` is **false**: `>` inside `[[ ]]` compares
  strings, and "1" sorts before "9". Use `(( ))` or `-gt` for numbers.
- In q8 the order matters: `-f` and `-d` follow symlinks, so `files/link`
  would be reported as `file` if `-L` were not tested first.
- `/dev/null` exists but is neither a regular file nor a directory: it is a
  character device (`-c`).
- In q10 the regex is written **without quotes**. Quoted, `=~` matches the
  text literally.
