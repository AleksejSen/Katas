# Git Kata Lab: a practice machine for git in Docker

Practice on a disposable Ubuntu 24.04 machine called `git-lab`. There are
two tracks:

- **Exercises** (`e00`-`e23`): one part of git each, from the first
  `git config` to submodules and signed commits. Each comes with a
  thorough guide and tasks on a prepared repository.
- **Challenges** (`01`-`10`): broken repositories from real life: a
  commit on the wrong branch, lost work, a bad commit somewhere in 200,
  a secret in the history. Fix them with what you learned.

`kata start` builds the repository for a task in `~/practice/`. You work
on it with git, and `kata check` **inspects the repository**: commits,
branches, the staging area, files, config, and the answers you saved in
`~/answers/`.

Nothing you do in the lab touches your own computer or your own git
settings. Break it freely and reset it in seconds.

## Quick start

```bash
cd git_kata/lab
./lab.sh            # builds the image (first time) and opens a shell as "student"
```

Inside the lab:

```bash
kata list           # all exercises and challenges + status
kata start e0       # set up exercise e00 and show the task
kata learn e0       # read the guide: concepts explained with examples
kata hint e0        # stuck? hints first...
kata check e0       # check your work
kata solution e0    # ...reference solution as a last resort
kata start 1        # the same for challenge 01
```

Start with **e0**: it sets your name, email and editor, which every later
exercise needs. The prompt shows the current branch and `*`/`+`/`%` for
unstaged, staged and untracked changes.

## Exercises

| # | Exercise | You practise |
|---|----------|--------------|
| e00 | Setup and config | `user.name/email`, `core.editor`, system/global/local, `--show-origin`, `--unset`, aliases, `!` aliases |
| e01 | First commits | `init`, reading `status`, `add`, `commit -m/-a`, subject + body, `log --oneline/--format`, `rm`, `mv`, `.gitkeep` |
| e02 | The staging area | `status -s`, `diff` vs `diff --staged`, `restore`, `restore --staged`, `add -p`, undoing `add .` |
| e03 | Reading status, diff and log | hunk headers, rename/mode/binary diffs, `--word-diff`, `-w`, `log -S/--grep/--author/-- path`, `show REV:file`, `blame -L`, `shortlog -sn` |
| e04 | Ignoring and cleaning | `.gitignore` patterns, `!` exceptions, `/anchored`, `rm --cached`, `.git/info/exclude`, `core.excludesFile`, `check-ignore -v`, `clean -n/-fd/-X` |
| e05 | Undo | `reset --soft/--mixed/--hard`, `ORIG_HEAD`, `revert`, `restore --source` |
| e06 | Fixing commits | `commit --amend`, `--reset-author`, `--author`, `rebase --exec`, `.mailmap` |
| e07 | Branches | `switch -c`, `branch START`, `-m`, `-d/-D`, `--merged`, `A..B`, detached HEAD and keeping its commits |
| e08 | Merging | fast-forward, merge commits and parents, `--no-ff`, `--ff-only`, `--squash`, `--abort`, `--first-parent`, undoing a merge |
| e09 | Merge conflicts | markers, `zdiff3`, `--ours/--theirs`, a real code conflict, modify/delete, index stages, mergetool, rerere |
| e10 | Rebase | `rebase main`, ff after rebase, conflicts (ours/theirs swapped), `--onto`, the golden rule |
| e11 | Interactive rebase | reorder, `fixup`, `squash`, `reword`, `drop`, `edit` + split, `--fixup` + `--autosquash`, `--exec` |
| e12 | Cherry-pick | `-x`, ranges, conflicts, `-n`, `git cherry -v` |
| e13 | Stash | `push -u -m`, `pop --index`, the stack, `apply`/`drop`, `stash branch`, stashing one file |
| e14 | Tags | annotated vs lightweight, `describe`, `A..B` between releases, pushing tags, moving a tag |
| e15 | Remotes | clone, remote-tracking branches, upstreams, rejected push, `pull --rebase`, fetch vs pull, `--prune`, `--delete`, second remote, `--force-with-lease` (with a simulated teammate) |
| e16 | Reflog | undoing reset, branch -D, amend and rebase with `reflog`, `BRANCH@{1}` |
| e17 | Bisect | manual bisect, `bisect run`, exit 125 to skip, `bisect log`, reverting the culprit |
| e18 | Git objects | `cat-file`, `ls-tree`, `rev-parse REV:path`, shared blobs, `hash-object`, `write-tree`, `commit-tree`, `update-ref`, `gc` |
| e19 | Hooks | `core.hooksPath`, pre-commit (staged content), commit-msg, pre-push (stdin), `--no-verify`, server-side hooks |
| e20 | Attributes | `text=auto`, `eol`, `--renormalize`, `binary`, textconv diff driver, `export-ignore`, `merge=union`, custom merge driver |
| e21 | Submodules and subtree | `submodule add`, pinning versions, `--recurse-submodules`, `subtree add/pull --squash` |
| e22 | Signed commits | SSH signing, allowed signers, `verify-commit`, signed tags, `%G?`, GPG signing |
| e23 | Git LFS | `lfs install`, `lfs track`, pointers, push/clone, `lfs migrate import` |

## Challenges

Each challenge describes the end state, not the steps. Pick your own
tools.

| # | Challenge | You practise |
|---|-----------|--------------|
| 01 | Committed on the wrong branch | stash, `branch`, `reset --hard`, `rebase --onto`, cherry-pick |
| 02 | Lost work | reflog after `reset --hard` and `branch -D`, a dropped stash via `fsck --unreachable` |
| 03 | The commit that broke pricing | writing a bisect script (with exit 125), `bisect run`, revert and push |
| 04 | The reverted merge | why re-merging fails, reverting the revert |
| 05 | Clean up the branch before the PR | rebase onto main, rebuilding commits, `--force-with-lease` |
| 06 | A secret in the history | `git filter-repo --replace-text --invert-paths`, force-pushing all branches and tags |
| 07 | Push rejected | diverged history, `pull --rebase` with a conflict |
| 08 | The big merge | several conflicts, a followed rename, modify/delete, hidden tests |
| 09 | Split the big commit | `reset HEAD~1` + `add -p` |
| 10 | Release day | changelog from conventional commits, version bump, annotated tag, push |

## Managing the lab

| Command | What it does |
|---------|--------------|
| `./lab.sh` | start (if needed) and open a shell as `student` |
| `./lab.sh root` | shell as root |
| `./lab.sh reset` | throw the machine away and start a fresh one |
| `./lab.sh down` | stop and remove the container |
| `./lab.sh rebuild` | rebuild the image (after changing `Dockerfile` or `bin/`) |
| `./test.sh [id...]` | test exercises in a separate container (see below) |

`kata start N` can be run again at any time to reset one exercise. It
**replaces** `~/practice/eNN/`, so copy anything you want to keep first.

## How it works

```
lab/
├── Dockerfile          Ubuntu 24.04 + git, git-lfs, gnupg; user "student" with sudo
├── lab.sh              build / run / shell helper
├── test.sh             runs every SOLUTION.md against its checker
├── bin/kata            the runner (installed in /usr/local/bin)
├── exercises/          mounted read-only at /kata/exercises
│   ├── lib.sh          helpers for building and checking repositories
│   └── eNN-name/
│       ├── README.md   the tasks
│       ├── LEARN.md    guide: concepts, commands, real output, cheat sheet
│       ├── HINTS.md
│       ├── SOLUTION.md ```bash blocks are run by test.sh; ```text blocks are only shown
│       ├── setup.sh    builds the repository in ~/practice/eNN (runs as root)
│       └── check.sh    inspects the repository and ~/answers/eNN (root)
└── challenges/         mounted read-only at /kata/challenges, same layout
    └── lib.sh          pass/fail/finish and other shared helpers
```

### Adding an exercise

Scripts start with `source "$(dirname "$0")/../lib.sh"` (challenges:
`../../exercises/lib.sh`). `$P` is `~/practice/eNN`, `$A` is
`~/answers/eNN`.

In `setup.sh` git runs as root with fixed authors and a clock that ticks
one hour per commit, so every setup builds the **same commit hashes**:

| Helper | Does |
|--------|------|
| `fresh_dirs` | empty `$P` and `$A` |
| `ensure_identity` | gives student a placeholder name/email if e00 was skipped |
| `new_repo DIR` | `git init -b main` and `cd` into it |
| `put FILE LINE...` | write lines to a file (creates folders) |
| `save "msg" FILE...` | add the files and commit |
| `commit "msg" [opts]` | commit what is staged |
| `tick` | advance the clock (before `merge`, `tag -a`, ...) |
| `author "Name" email` | author of the next commits |
| `give_to_student` | `chown` everything to student (last line) |

In `check.sh`, run git **only through `sgit`** (git as student, with
`GIT_OPTIONAL_LOCKS=0`), so the checker never leaves root-owned files in
a repository:

| Helper | Checks |
|--------|--------|
| `check_git REPO EXPECTED LABEL ARGS...` | output of `git -C REPO ARGS` (spacing ignored) |
| `msgs REPO [REV]` | commit subjects, oldest first |
| `files_in REPO REV` | `--name-status` of one commit |
| `clean_tree REPO` | no staged or unstaged changes |
| `check_output qN EXPECTED LABEL` | answer file (spacing ignored); `check_sorted` ignores order |
| `check_word qN REGEX LABEL` | one-word answer, any case |
| `check_cmd qN REGEX LABEL` | answer file contains a matching line |
| `check_hash qN FULLHASH LABEL` | answer is that hash, at least 7 characters |
| `ok TEST... -- LABEL` | any test command |

`./test.sh e05` starts a separate `git-kata-test` container, runs
`kata start` (the check must fail), runs the ```bash blocks of
`SOLUTION.md` as student, and runs `kata check` again (it must pass).
Write interactive steps so they can be scripted: `printf 'y\nn\n' | git
add -p`, `GIT_SEQUENCE_EDITOR="sed -i ..." git rebase -i`,
`GIT_EDITOR=true git merge --continue`.
