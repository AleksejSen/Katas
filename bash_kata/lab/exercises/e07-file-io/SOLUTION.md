# Solution: file I/O

```bash
# q1.sh
echo 'Hello, File!' > out/q1.txt
echo 'This is appended.' >> out/q1.txt
cat out/q1.txt

# q2.sh
n=0
while IFS= read -r line; do
    ((n++))
    echo "$n: $line"
done < servers.txt

# q3.sh
ls servers.txt /nonexistent > out/q3.out 2> out/q3.err
echo "out: $(wc -l < out/q3.out) lines, err: $(wc -l < out/q3.err) lines"

# q4.sh
cat > out/app.conf <<EOF
# generated for $USER on $(hostname)
user=$USER
path=\$HOME/app
EOF

# q5.sh
wc -w <<< "$1"

# q6.sh
exec 3< servers.txt
read -r first <&3
read -r second <&3
echo "$first"
echo "$second"
exec 3<&-

# q7.sh
comm -13 <(sort old.txt) <(sort new.txt)

# q8.sh
log() {
    local level=$1; shift
    echo "[$level] $*" >> out/q8.log
    [[ $level == ERROR ]] && echo "[$level] $*" >&2
    return 0
}
log INFO starting
log ERROR disk full
log INFO done

# q9.sh
exec > out/q9.log 2>&1
echo one
echo two >&2
echo three

# q10.sh
if (( $# > 0 )); then
    exec < "$1"
fi
while IFS= read -r line; do
    echo "${line^^}"
done
```

## Why

- `>` truncates the file every time, so q1 is the same after any number of
  runs; only the second line uses `>>`.
- In q4 the delimiter `EOF` is **not** quoted, so the body is expanded like
  a double-quoted string; `\$` keeps one dollar literal. `<<'EOF'` would
  expand nothing.
- `exec 3< file` opens the file once and keeps the position: each `read`
  continues where the last one stopped. Reading with `< file` twice would
  give the first line twice.
- `exec > file` without a command redirects the **rest of the script**.
  Handy for cron jobs: `exec >> /var/log/job.log 2>&1` as the first line.
- In q8, `return 0` makes the function succeed even when the `[[ ]]` test
  is false (a function returns the status of its last command).
