# Who is who: getent, compgen, id and account lookups

**Scenario:** an auditor asks: who has accounts on this machine? Who can
log in? Who has admin rights? Which groups does each person really belong
to? In part 1, use lookups only: **don't change any account**. In part 2,
repair the problems that the audit found (challenge 01 covers creating
accounts).

Practice files: none · Answers: `~/answers/e11/`

The setup created the groups `e11devs`, `e11ops`, `e11audit` and the users
`kate`, `leo`, `mia`, `nina`, `omar` and `svc-backup`.

---

## Part 1: look up (do not change anything)

1. Every **username** on the system, sorted → `q1`.
2. The **number of groups** on the system → `q2`.
3. kate's **UID** → `q3`.
4. **All groups** kate belongs to (primary and supplementary), one per line,
   sorted → `q4`.
5. The **supplementary members** of `e11devs`, as listed in the group
   database → `q5`.
6. **Everyone** in `e11ops`, including users whose **primary** group it is.
   One name per line, sorted → `q6`.
7. leo's **home directory and login shell** as `home:shell` → `q7`.
8. Every account with **UID 0** → `q8`.
9. How many **human** accounts are there (UID 1000 up to, not including,
   65534)? → `q9`.
10. Which account has **UID 990**? → `q10`.
11. How many accounts **cannot log in** because their shell is `nologin` or
    `false`? → `q11`.
12. Who is in the **`sudo`** group (supplementary members, as listed)? → `q12`.
13. Is **nina's** password locked? Save the **status letter** that
    `passwd -S` shows (`P`, `L` or `NP`) → `q13`.
14. kate's **full name** (the GECOS/comment field) → `q14`.
15. kate's password must be changed every **N** days. Find N in her
    password-ageing settings → `q15`.
16. Which **TCP port** does the service named `ssh` use, according to the
    system's services database? Just the number → `q16`.
17. kate's groups as **numeric IDs** (GIDs), one per line, sorted
    numerically → `q17`.
18. An admin gave **leo** a sudo rule. Which **command** may leo run as
    root? Ask sudo itself (as yourself, you can list another user's
    rights), and save the full path of the command with its arguments
    → `q18`.

## Part 2: repair and adjust accounts

Do part 1 first: some part 1 answers show the accounts before these changes.
You need `sudo` for the changes. Read section 8 of `kata learn e11` first.

19. Which shells does the system accept as **valid login shells**? Save
    the list without comment lines → `q19`.
20. Which accounts have a login shell that **does not exist** on disk?
    These users cannot log in. Usernames, one per line → `q20`.
21. mia wants **dash** as her login shell. Change it with `chsh`.
22. omar cannot log in. Give him `/bin/bash` as his login shell.
23. omar also has **no home directory**. Make `/home/omar` with the
    default files from `/etc/skel`. omar must own it, and other users must
    not have access to it.
24. omar's full name is wrong. Change it to `Omar Olsson`.

When you are done: `kata check e11`. Stuck? `kata hint e11`.
