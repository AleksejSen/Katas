# Solution: interactive rebase

## 1. history/

```text
$ cd ~/practice/e11/history
$ git rebase -i --root
```

In the editor, turn the plan into this (hashes differ), then save and
close. For the `reword` line git opens the editor again for the message.

```text
pick 1a1a1a1 Initial commit
pick 2b2b2b2 Add parser
fixup 4d4d4d4 fix typo
pick 3c3c3c3 Add tests for parser
pick 6f6f6f6 Add formatter
fixup 7a7a7a7 Formatter: handle empty input
reword 8b8b8b8 Add formater docs
pick 0d0d0d0 Add CLI
pick 9c9c9c9 Add tests for CLI
```

The `WIP` line is deleted (or `drop 5e5e5e5 WIP`).

The same without an editor, for the test runner: a small script writes
the plan, and `sed` fixes the reworded message.

```bash
cd ~/practice/e11/history
cat > /tmp/plan.py <<'PY'
import sys
todo = sys.argv[1]
picks = [l.split(" ", 2) for l in open(todo) if l.startswith("pick ")]
hash_of = {subject.strip(): h for _, h, subject in picks}
plan = [("pick", "Initial commit"), ("pick", "Add parser"), ("fixup", "fix typo"),
        ("pick", "Add tests for parser"), ("pick", "Add formatter"),
        ("fixup", "Formatter: handle empty input"), ("reword", "Add formater docs"),
        ("pick", "Add CLI"), ("pick", "Add tests for CLI")]
open(todo, "w").write("".join(f"{cmd} {hash_of[s]} {s}\n" for cmd, s in plan))
PY
GIT_SEQUENCE_EDITOR="python3 /tmp/plan.py" GIT_EDITOR="sed -i 1s/formater/formatter/" \
    git rebase -i --root
git log --oneline
```

## 2-3. autosquash/

```bash
cd ~/practice/e11/autosquash
sed -i "s/return user == 'admin'/return user in USERS/" login.py
login=$(git log --format=%h --grep='^Add login$')
git commit -a --fixup="$login"          # "fixup! Add login"
git log --oneline
first=$(git rev-list --max-parents=0 HEAD)
GIT_SEQUENCE_EDITOR=true git rebase -i --autosquash "$first"
git log --oneline                       # the four original subjects
```

With a real editor, `git rebase -i --autosquash` shows the plan with
`fixup ... fixup! Add login` already moved below `Add login`; you only
save.

## 4-5. exec/

```bash
cd ~/practice/e11/exec
git rebase --exec 'sh test.sh' --root || true    # stops after "Document add"
git log -1 --format=%s > ~/answers/e11/q4
sed -i 's/return a - b/return a + b/' calc.py    # the bug (sub's own a - b is not there yet)
git commit -a --amend --no-edit
git rebase --continue                            # test runs again, then the rest
git log --oneline
```

## 6. split/

```bash
cd ~/practice/e11/split
GIT_SEQUENCE_EDITOR="sed -i 's/^pick \(.*\) Add a and b$/edit \1 Add a and b/'" git rebase -i --root
git reset HEAD~1           # undo the commit, keep a.txt and b.txt
git add a.txt && git commit -m "Add a"
git add b.txt && git commit -m "Add b"
git rebase --continue
git log --oneline

# 7
echo fixup > ~/answers/e11/q7
```
