# Daily drill: the everyday commands in one shift

**Scenario:** you are the new admin of a small web shop. This is your first
shift. Do the usual daily work: files, logs, users, archives, the network,
SSH, cron and some short scripts.

Practice files: `~/practice/e29/` · Answers: `~/answers/e29/`

This drill repeats the most important commands from e01–e28. Do it often.
Each `kata start e29` makes **new random data**, so the answers change
each time. You cannot remember them. You must type the commands again.

Work in `~/practice/e29/` (`cd ~/practice/e29`). Save each answer to
`~/answers/e29/qN`. Usually the answer is the output of a command:
`wc -l < /var/log/kata-web/access.log > ~/answers/e29/q5`. Some tasks
have no answer file. For these tasks, the checker examines the machine.

For paths in an answer, use paths that start with `project/`. To get these
paths, run the command from `~/practice/e29/`.

Some tasks need root. Use `sudo`.

The second host is **`web02`** (`192.168.29.2`). The account on web02 is
**`ops`**, with the password **`ops123`**.

Read the guide first: `kata learn e29`.

---

## 1. Files and navigation

1. Make the directories `work/src`, `work/docs` and `work/backup` with
   **one** command.
2. Copy `project/` to `work/src/project`. Keep the permissions and the
   timestamps.
3. Make a symbolic link `work/current` that points to `work/src/project`.
4. `project/` contains one hidden file. Save its name → `q4`.

## 2. Viewing files

5. How many lines are in `/var/log/kata-web/access.log`? Save only the
   number → `q5`.
6. Save the last 20 lines of `access.log` → `q6`.
7. Save lines 50 to 60 of `access.log` (11 lines) → `q7`.
8. One line in `config/app.conf` has a Windows line ending (`\r\n`). Save
   the number of that line → `q8`.
83. `config/site.conf.new` is a new version of `config/site.conf`. Save
    the differences in the unified format → `q83`.
84. Apply the patch from q83 to `config/site.conf` with `patch`. After
    this step, `config/site.conf` is the same as `config/site.conf.new`.

## 3. find

9. Find the files under `project/` that are larger than 1 MiB. Save the
   paths → `q9`.
10. Find the `.log` files under `project/` that were changed more than 30
    days ago. Save the paths → `q10`.
11. Which file under `project/` was changed last? Save its path → `q11`.
12. Delete all **empty files** (not directories) under `project/` with one
    `find` command.
13. Copy all `.conf` files under `project/` into `work/backup/` with one
    `find` command.

## 4. grep

Tasks 14, 15, 17 and 18 use `logs/app.log`.

14. How many lines contain `ERROR`? Save the number → `q14`.
15. Save all lines that contain `timeout` in uppercase or lowercase
    → `q15`.
16. Which files under `project/` contain the text `db_password`? Include
    hidden files. Save only the file paths → `q16`.
17. Save the line with `FATAL` and the 2 lines after it → `q17`.
18. Save all the different e-mail addresses in the log. Put one address
    on each line, and sort them → `q18`.

Tasks 80 to 82 use `data/firewall.log`.

80. Save all the different IPv4 addresses in the log, sorted
    (`sort -u`) → `q80`.
81. Which 3 source addresses (`SRC=`) have the most `BLOCK` lines? Save
    them in the `uniq -c` format, with the highest count first → `q81`.
82. How many lines contain the address `10.0.0.4`? Do not count lines
    that contain only `10.0.0.40` → `q82`.

## 5. Columns, sorting and counting

19. `data/sales.csv` has a header line. Save the different regions,
    sorted, in UPPERCASE → `q19`.
20. Find the 5 IP addresses with the most requests in `access.log`. Save
    them in the `uniq -c` format, with the highest count first → `q20`.
21. Save the 3 rows of `sales.csv` with the highest `qty` (column 4),
    without the header → `q21`.
22. `data/inventory.txt` lists hosts. Show the hosts with the status
    `down` on the screen, and save the same lines to `q22`, with one
    command line (`tee`).
85. Save the total of the `qty` column (column 4) of `sales.csv`. Use
    `paste` and `bc` → `q85`.
86. Which dates occur in only one row of `sales.csv`? Save these dates,
    sorted → `q86`.
87. Sort `sales.csv` by region (A to Z). In each region, sort by `qty`,
    highest first. Keep the header line on top → `q87`.
88. Save `sales.csv` without the `date` column. Keep the header line
    → `q88`.

## 6. sed

23. Save `config/app.conf` without the comment lines and the empty lines
    → `q23`.
24. In `config/app.conf`, replace all `localhost` with `db.internal`. Edit
    the file in place, and keep a backup copy `config/app.conf.bak`.
25. For each `ERROR` line of `logs/app.log`, save only the time and the
    message: `10:15:02 db timeout after 30s` → `q25`. Use `sed -E` with
    capture groups.

## 7. awk

26. For each region in `sales.csv`, calculate the revenue (the sum of
    `qty * price`). Save `region total` lines, sorted by region → `q26`.
27. Save the total of the bytes column (field 10) of `access.log`
    → `q27`.
28. For each request with the status `500` in `access.log`, save the IP
    and the path, separated by a space → `q28`.

## 8. Pipes and redirection

29. Run `bin/report.sh`. Save its standard output to `q29` and its error
    output to `q29.err`.
30. Run `bin/report.sh` again. Save the two outputs together in one file
    → `q30`.
31. How many lines does `bin/report.sh` write to the error output? Do not
    write to a temporary file. Send the standard output to `/dev/null`
    → `q31`.

## 9. Archives

32. Make `work/backup/project.tar.gz` from `project/`. Do not include the
    `*.log` files.
33. Save the list of files in `archives/release.tar.gz` → `q33`.
34. Extract **only** `release/VERSION` from this archive into `work/`.
    Save the content of the file → `q34`.
35. Make the zip file `work/docs.zip` from `project/docs/`.

## 10. Users, groups and permissions

36. Make the group `webdev`.
37. Make the user `maria` with a home directory, the shell `/bin/bash`
    and the supplementary group `webdev`. Set a password for maria. The
    password must expire after a maximum of 90 days.
38. The user `tom` exists. Add `tom` to the groups `webdev` and `adm`.
    `tom` must stay in the current groups.
39. Delete the user `intern29` and the home directory of `intern29`.
40. Lock the account `contractor`. Do not delete it.
41. Make the directory `/srv/webshare` with the owner `maria`, the group
    `webdev` and the mode `rwxrws---` (new files get the group
    `webdev`).
42. Set the permissions of `project/bin/deploy.sh` to `rwxr-x---`.

## 11. Processes and the system

43. Which process uses the most memory (RSS)? Save its PID → `q43`.
44. Stop that process.
45. Show the disk usage of each item in `project/` in human-readable
    units, largest first → `q45`.
46. How many CPUs does this machine have? → `q46`.

## 12. Services and logs

47. The service `kata-e29-api` runs, but it does not start at boot.
    Enable it. Do not stop it.
48. How many journal messages of `kata-e29-api` have the priority `err`
    or higher? → `q48`.
49. The service logged one message with the priority `crit`. Save the
    text of the message (one line) → `q49`.
50. How many requests with the status `404` are in
    `/var/log/kata-web/access.log.2.gz`? Do not extract the file → `q50`.
51. Which IP sent the most requests in **all three** access logs
    (`access.log`, `access.log.1`, `access.log.2.gz`) together? → `q51`.
52. How many lines in `/var/log/kata-web/error.log` are from 10:00 to
    10:59? → `q52`.
53. A program writes to `/var/log/kata-web/live.log` now. Follow the file
    with `tail -f`. Wait for the line with `DEPLOY-CODE`. Save the code
    → `q53`.

## 13. Network

54. Which IPv4 address (with prefix) does this machine have on the
    `192.168.29.0/24` network? → `q54`.
55. Save the IP address of the default gateway → `q55`.
56. Send exactly 3 pings to `web02`. Save the line that contains
    `packet loss` → `q56`.
57. On which TCP port does the `kata-api` process listen? → `q57`.
58. Which PID listens on that port? Use `lsof` → `q58`.
59. Get `/status` from the API with `curl`. Save the body → `q59`.
60. Save the value of the response header `X-Kata-Token` → `q60`.
61. Save only the HTTP status code of `/admin` → `q61`.
62. Send a POST request to `/deploy` with the form field
    `version=2.4.1`. Save the response → `q62`.
63. A program on this machine has an open (`ESTAB`) TCP connection to
    web02. Save the name of the program → `q63`.
64. Save the remote port of that connection → `q64`.
65. Test the ports 22, 80, 443, 8080 and the port from q64 on web02 with
    `nc -z`. Save the open ports, one on each line → `q65`.

## 14. SSH, scp and rsync

66. Make an **ed25519** key pair at `~/.ssh/id_ed25519` with the comment
    `student@e29`. You can use an empty passphrase.
67. Install your public key for `ops@web02`.
68. In `~/.ssh/config`, make the host alias `web`. `ssh web` must connect
    to web02 as `ops` with your new key.
69. Do not open a shell. Run `echo $SSH_CONNECTION` on web02, and save
    the output → `q69`. Use the correct quotes.
70. Copy `~/logs/app-web02.log` from web02 to `work/` with `scp`.
71. Copy `work/backup/project.tar.gz` to `~/uploads/` on web02 with
    `scp`.
72. Mirror `project/docs/` to `~/docs/` on web02 with `rsync`. web02 has
    an old file that is not in your copy. The mirror must delete it. Do a
    dry run first.
73. Make the SSH server of **this** machine (not web02) safer with the
    file `/etc/ssh/sshd_config.d/90-e29.conf`:
    - no root login
    - no password login (keys only)
    - no X11 forwarding

    Make sure that the configuration is correct. Then restart the `ssh`
    service.

## 15. vim

74. Edit `config/vim-me.conf` with **vim** (not sed):
    - change `debug = true` to `debug = false`
    - delete the line with `legacy_mode`
    - replace all `http://` with `https://` (`:%s`)
    - add the line `max_conn = 200` at the end
    - save and quit

## 16. cron

75. Add a cron job for `student`: every day at 02:30, run
    `~/practice/e29/work/backup.sh ~/practice/e29/project`. Append both
    outputs to `~/practice/e29/work/backup.log`.
76. Add a second job: every 15 minutes, from 08:00 to 17:59, Monday to
    Friday, run `~/practice/e29/bin/healthcheck.sh`.

## 17. Bash scripts and loops

77. Write `work/backup.sh DIR`. Make it executable.
    - no argument: write `usage: backup.sh DIR` to stderr and exit with 2
    - DIR is not a directory: write `no such directory: DIR` to stderr
      and exit with 1
    - else: make `~/practice/e29/work/backup/<name of DIR>-<YYYY-MM-DD>.tar.gz`
      from DIR, write the path of the archive to stdout, exit with 0.
      The archive must contain `<name of DIR>/...` paths.
78. Rename all `.txt` files in `inbox/` to `.md` with a `for` loop. Some
    names contain spaces. Do not change other files.
79. Write `work/hostcheck.sh FILE`. Make it executable. FILE has
    `name address` lines (example: `data/hosts.txt`). Read the file with a
    `while read` loop. Ignore empty lines and lines that start with `#`.
    For each host, send 1 ping with a timeout of 1 second. Then write
    `name up` or `name down`.

When you are done: `kata check e29`. If you need help: `kata hint e29`.
