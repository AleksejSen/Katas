# Solution: basics

```bash
# q8.sh
whoami
ls -A incoming | wc -l
echo done

# q9.sh
mkdir -p "$1" 2>/dev/null && echo ok || echo failed

# q10.sh
pwd
cd project/logs || exit 1
pwd
```

Tasks 1-7:

```bash
cd ~/practice/e01
A=~/answers/e01

mkdir -p project/{data,logs,scripts}                       # 1

echo 'Hello, Bash!' > project/scripts/test.txt             # 2
cp project/scripts/test.txt project/data/
mv project/scripts/test.txt project/logs/

chmod u+x project/data/test.txt                            # 3
chmod 600 project/logs/test.txt

cd project/logs && touch log{1..5}.txt && ls log[2-4].txt > $A/q4; cd ../..   # 4

rm incoming/*.tmp incoming/~*                              # 5

mkdir project/data && echo created                         # 6 (fails: exists)
mkdir project/data || echo exists > $A/q6
[ -z "$(ls -A project/scripts)" ] && touch project/README

ln -s project/logs/log5.txt latest.log                     # 7
```

## Why

- `{data,logs,scripts}` is **brace expansion**: bash writes out three words
  before `mkdir` runs. `{1..5}` does the same with a range.
- `[2-4]` is a **glob**: it matches existing file names. Brace expansion
  makes words whether or not the files exist.
- `*.tmp` must match to the **end** of the name, so `build.tmp.keep` stays.
- `a && b || c` is not a real if/else: `c` also runs when `b` fails. For
  `echo` that never happens, so it is fine here.
- In q9 `2>/dev/null` hides mkdir's own error message; `|| echo failed`
  prints ours.
