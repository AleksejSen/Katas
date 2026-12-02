# Bash scripting for admins: real tools

**Scenario:** the commands from the other exercises become **tools**:
scripts that other admins and cron can run safely. Each one is short,
but each must handle bad input, report through exit codes and stderr,
clean up after itself and pass `shellcheck`.

Practice files: `~/practice/e28/`. The six scripts are already there,
empty and executable. Fill them in. The checker runs them with many
inputs. (The language basics, i.e. `if`, test flags, loops and functions,
are in e26, arrays and I/O in e27. Do those first.)

Every script must:
- start with `set -euo pipefail` (or explain to yourself why not)
- print errors and usage on **stderr**, results on **stdout**
- exit `0` on success, `1` on failure, `2` on wrong usage (the usage line
  starts with `usage:`)

---

## 1. `disk-alert.sh [-t PERCENT] MOUNT...`

For each mount point print `ALERT MOUNT N%` when its usage (`df`) is **at
or above** the threshold (default **90**), otherwise `OK MOUNT N%`. Every
alert also goes to the **journal** with the tag `disk-alert` and the
message `MOUNT at N%`. Exit 1 if there was any alert, 0 otherwise.
A path that doesn't exist: `ERROR PATH not found` on stderr, exit 2. A
non-numeric threshold or no mount points: usage, exit 2.

```
$ ./disk-alert.sh -t 50 / /tmp
ALERT / 58%
OK /tmp 3%
```

## 2. `users.sh`

Print the **login users**, meaning UID 1000–59999 whose shell isn't
`nologin` or `false`, as `NAME UID HOME`, sorted by UID. Read
`/etc/passwd` into an array with **`mapfile`** (or `readarray`).

## 3. `svc-check.sh UNIT...`

Print `UNIT STATE` per unit, where STATE is `active`, `inactive`, `failed`,
or `missing` (the unit doesn't exist). The **exit status** is the number of
units that are not active. Try it on `cron`, `kata-e28-broken`,
`kata-e28-idle` and `kata-e28-nope`. Careful: what does `systemctl
is-active` say about a unit that doesn't exist?

## 4. `deploy.sh -v VERSION`

Deploy `dist/app-VERSION.tar.gz` (relative to the script's own directory):

- unpack it into a **temporary directory** (`mktemp -d`) that is removed
  when the script ends, **however** it ends, including `kill`
- refuse (exit 1) if the tarball's `VERSION` file doesn't match
- move it to `releases/VERSION` and point the symlink `current` at it
- print `deployed VERSION`
- **never two deploys at the same time**: a second one exits 1 with
  `error: another deploy is running`. Use `flock`.
- no `-v`: usage, exit 2. Unknown version: `error: no such release
  VERSION`, exit 1.
- If the variable `DEPLOY_PAUSE` is set, `sleep` that many seconds right
  after unpacking. The checker uses it to test the lock and the cleanup.

`dist/app-2.0.tar.gz` is mislabelled on purpose.

## 5. `prune.sh -d DIR -k KEEP [-n]`

Keep the `KEEP` **newest** (by modification time) `*.tar.gz` files in
`DIR` and delete the others, printing `deleted NAME` for each, oldest
first. With `-n` (dry run) print `would delete NAME` and delete nothing.
Other files are never touched. File names may contain **spaces**.

## 5b. `setconf.sh FILE KEY VALUE`

Sets `KEY=VALUE` in a `key=value` config file: replaces the line of KEY
if there is one (only that line), or appends it. The change must be
**atomic**: write the new content to a temporary file **in the same
directory**, then `mv` it over FILE, so a program reading FILE never sees
a half-written file. Keep FILE's permissions. FILE missing:
`error: no such file: FILE`, exit 1. Wrong arguments: `usage:`, exit 2.
No temporary file may be left behind, also not when something fails.

## 6. Schedule it

Add a line to **your** crontab that runs `disk-alert.sh` for `/` **every 10
minutes**, with its output going to the journal (`logger`).

## 7. Lint it

All six scripts must pass `shellcheck -S warning` without findings.

When you are done: `kata check e28`. Stuck? `kata hint e28`.
