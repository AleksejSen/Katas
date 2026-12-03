# Learn: hunting a regression

A **regression** is something that used to work and doesn't any more.
The recipe:

1. **Define good and bad precisely**, ideally as a script that exits
   0 or 1. ("SUMMER gives 80" is testable; "pricing feels off" isn't.)
2. **Find a good commit**: a release tag usually works (`v3.0`). The bad
   one is usually `main`.
3. **Bisect** (e17): `git bisect start BAD GOOD`, `git bisect run SCRIPT`.
4. **Understand** the culprit: `git show HASH`. Is it really the cause,
   or did it just reveal another problem?
5. **Fix** without rewriting shared history: `git revert HASH` (e05), or
   a new commit that fixes forward, plus a test so it can't come back.

## Writing a bisect test script

```sh
#!/bin/sh
python3 -B -c 'import price' 2>/dev/null || exit 125     # can't judge: skip
python3 -B -c 'from price import final_price; assert final_price(100, "SUMMER") == 80'
```

| Exit status | bisect does |
|-------------|-------------|
| 0 | good |
| 1-127 (not 125) | bad |
| 125 | skip this commit |
| 128+ | abort the bisect |

- Keep the script **outside** the repository (or untracked), so checking
  out old commits doesn't change or delete it.
- Test only the one thing you're hunting. If the script also fails for
  unrelated reasons (a different bug, a missing dependency), bisect
  finds the wrong commit.
- Use `python3 -B` (no `.pyc` cache), or a stale cache from another
  commit can be used by mistake.

## After bisect

```bash
git rev-parse refs/bisect/bad    # the culprit, for scripts
git bisect log                   # the whole session, including skips
git bisect reset                 # always, before you change anything
```

Then revert on the shared branch and push. If later commits changed the
same lines, the revert conflicts; resolve it as in e09.
