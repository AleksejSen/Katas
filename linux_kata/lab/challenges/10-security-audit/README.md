# Security audit: find, grep and sed across the system

**Scenario:** An audit is due on Friday. The checklist asks you to find leaked
credentials, fix insecure config, spot recently changed files, and find
privilege-escalation risks. The configuration lives in `/etc/app/` (many
files in subdirectories).

### Tasks

1. A plaintext **database password** (`db_password=`) was committed into one
   of the config files under `/etc/app`. Which file? (Templates ending in
   `.example` don't count.) Write its full path to
   `~/answers/10-password-file.txt`.

2. Several `.conf` files under `/etc/app` contain `debug=true`. Change it
   to `debug=false` in **all** of them with a single command. Don't touch
   anything else in the files. Files that end in `.conf.example` must stay
   unchanged.

3. Someone changed config files in the **last 24 hours**. List the full
   paths of all files under `/etc/app` modified in the last 24 hours, sorted
   alphabetically, one per line. Record this **before** doing task 2,
   since editing changes modification times!
   → `~/answers/10-recent.txt`

4. There is a **SUID** program somewhere under `/usr/local` or `/opt` that
   doesn't belong there. It could give an attacker a root shell. Write its
   full path to `~/answers/10-suid.txt`, then **remove the SUID bit**
   (keep the file for the forensics team).

5. Some files under `/opt/legacy` are owned by a **user ID that no longer
   exists** (the account was deleted). How many?
   → `~/answers/10-nouser.txt`. Then give them all to `root:root`.

6. List the **usernames** of all accounts whose login shell is `/bin/bash`,
   sorted alphabetically, one per line. → `~/answers/10-bash-users.txt`

Check with:

```bash
kata check 10
```
