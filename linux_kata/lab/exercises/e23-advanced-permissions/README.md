# Beyond rwx: sudoers, ACLs, umask, attributes and capabilities

**Scenario:** the classic owner/group/other bits aren't enough on this
server. The ops team needs exactly one root command, a developer must act
as the web user, an old sudo rule hides a root shell, one person needs to
read a directory without joining its group, a file refuses to change even
for root, and a setuid binary is a security hole.

Files: `/srv/e23/` · Answers: `~/answers/e23/` · Users: `alice` (group
`ops`), `bob`, `carol`. All changes need `sudo`.

---

## sudo

1. Members of the group **`ops`** may run **exactly**
   `/usr/bin/systemctl restart kata-web` as root, **without a password**,
   and nothing else. Put the rule in `/etc/sudoers.d/ops` (use `visudo`).
2. `bob` may run **any** command, but **only as the user `www-data`** (not
   as root). Use `/etc/sudoers.d/bob`.
3. Which commands may `carol` run with sudo? Save the list as `sudo` shows
   it → `q3`.
4. One of carol's rules gives her a **root shell** (think: what can you do
   from inside a pager?). Remove that command from her rule, and keep the
   other one.

## ACLs

5. `bob` must be able to **read** the reports in `/srv/e23/reports/`
   (enter the directory, read the files) **without** changing its owner,
   group or mode (`750`). Files created there **later** must be readable
   by him too.
6. `/srv/e23/acl-mask.txt` has an ACL entry for `alice`. What are her
   **effective** permissions on it (like `rw-`)? → `q6`.

## umask

7. Which **umask** makes new files `640` and new directories `750`? →
   `q7` (4 digits not needed: e.g. `022`). Make it **your** default in
   `~/.bashrc`.

## File attributes

8. Change the content of `/srv/e23/motd.txt` to `maintenance tonight`.
   Even root gets `Operation not permitted`. Find out why and save the
   **attribute letter** that was blocking you → `q8`.
9. Make `/srv/e23/audit.log` **append-only**: lines can be added, but
   nothing can be overwritten or deleted, not even by root.

## Capabilities and setuid

10. `/usr/local/bin/kata-ping` is a copy of `ping` that doesn't work for
    normal users. Make it work for everyone **without** setuid root, by
    giving it only the one **capability** it needs.
11. List every file under `/usr` that has capabilities (paths only,
    sorted) → `q11`.
12. Someone left a **setuid-root** program in `/usr/local`. Save its path
    → `q12`, and remove the setuid bit (keep the file). Find out why
    exactly this program is dangerous with setuid.

## Shared directories

13. `/srv/e23/shared/old.txt` still carries ACL entries from a former
    team. Remove **all** of them in one go, so only the classic
    owner/group/other permissions are left.
14. `/srv/e23/shared` is the `ops` team's directory. Give it the group
    `ops`, and make sure every file created in it **later** gets the
    group `ops` automatically, whoever creates it.

When you are done: `kata check e23`. Stuck? `kata hint e23`.
