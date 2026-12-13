# Hints: daily drill

The hints give the command or the option. They do not give the full
answer. The section numbers in `kata learn e29` are the same as the
section numbers here.

## 1. Files and navigation

1. `mkdir -p` with braces: `work/{a,b,c}`.
2. `cp -a`. `cp -r` gives new timestamps.
3. `ln -s TARGET LINK`. A relative target is relative to the directory
   of the link: `src/project`.
4. `ls -A project`. Hidden names start with `.`.

## 2. Viewing files

5. `wc -l < FILE` shows only the number.
6. `tail -n`
7. `sed -n 'A,Bp'`
8. `cat -A` shows `\r` as `^M`. Then use `grep -n`.
83. `diff -u OLD NEW`. `diff` gives the exit status 1 when the files are
    different. This is not an error.
84. `patch FILE < PATCH`. Test with `--dry-run` first.

## 3. find

9. `-type f -size +1M`
10. `-name '*.log' -mtime +30`
11. `-printf '%T@ %p\n'`, then `sort -n` and `tail -n 1`.
12. `-type f -empty -delete`. Test without `-delete` first.
13. `-exec cp {} work/backup/ \;`

## 4. grep

14. `grep -c`
15. `grep -i`
16. `grep -rl`
17. `grep -A2`
18. `grep -oE` with a pattern for `name@domain`, then `sort -u`.
80. `grep -oE '([0-9]{1,3}\.){3}[0-9]{1,3}'`, then `sort -u`.
81. First `grep BLOCK`. Then `grep -oE 'SRC=[0-9.]+'` and `cut -d= -f2`.
    Then use the "top N" pipeline.
82. `grep -c` with `-w` (whole word) and `-F` (fixed text, `.` is a dot).

## 5. Columns, sorting and counting

19. `tail -n +2 | cut -d, -f2 | sort -u | tr a-z A-Z`
20. `cut -d' ' -f1 | sort | uniq -c | sort -rn | head -n 5`
21. `sort -t, -k4,4nr`
22. `grep ' down$' FILE | tee FILE2`
85. `cut -d, -f4`, then `paste -sd+` and `bc`. Skip the header first.
86. `cut -d, -f1 | sort | uniq -u` (`-u`: only one time, `-d`: more than one time).
87. Two keys: `sort -t, -k2,2 -k4,4nr`. Put `head -n 1` and the sorted
    lines in `( ...; ... )`.
88. `cut -d, -f1 --complement` or `cut -d, -f2-`.

## 6. sed

23. Two `d` commands: `/^#/d` and `/^$/d`.
24. `sed -i.bak 's/A/B/g'`
25. `sed -nE 's/^DATE (TIME) ERROR \[COMPONENT\] (MESSAGE)$/\1 \2/p'`.
    Write a regex for each part in capitals.

## 7. awk

26. `awk -F, '{s[$2] += $4 * $5} END {for (r in s) print r, s[r]}'`, then
    `sort`. Skip the header first.
27. `{s += $10} END {print s}`, or without awk:
    `cut -d' ' -f10 /var/log/kata-web/access.log | paste -sd+ | bc > $A/q27`
28. `$9 == 500 {print $1, $7}`

## 8. Pipes and redirection

29. `> FILE 2> FILE2`
30. `> FILE 2>&1`. The order is important.
31. `2>&1 >/dev/null | wc -l`. First, stderr goes to the pipe. Then
    stdout goes to /dev/null.

## 9. Archives

32. `tar -czf ... --exclude='*.log' project`
33. `tar -tzf`
34. Add the member name after the archive: `tar -xzf ARCHIVE -C work MEMBER`.
35. `zip -r`

## 10. Users, groups and permissions

36. `groupadd`
37. `useradd -m -s ... -G ...`, `passwd` or `chpasswd`, `chage -M`.
38. `usermod -aG A,B tom`. Without `-a`, tom loses the group `users`.
39. `userdel -r`
40. `usermod -L` or `passwd -l`. Do `passwd -S` to see the status.
41. `mkdir`, `chown maria:webdev`, `chmod 2770`.
42. `chmod 750`

## 11. Processes and the system

43. `ps -eo pid,rss,comm --sort=-rss | head`
44. `sudo kill PID`. Another user owns the process.
45. `du -sh project/* | sort -rh`
46. `nproc`

## 12. Services and logs

47. `systemctl enable`, not `enable --now`.
48. `journalctl -u UNIT -p err -o cat | wc -l`
49. `-p crit`
50. `zgrep -c`. Search for `" 404 `, so that a 404 in another field does
    not match.
51. `zcat -f FILES | cut ... | sort | uniq -c | sort -rn | head -n 1`
52. `grep -c '^2026/12/08 10:'`
53. `tail -f FILE`, or `tail -f FILE | grep DEPLOY`.

## 13. Network

54. `ip -br addr`
55. `ip route`. Look at the `default via` line.
56. `ping -c 3 web02 | grep 'packet loss'`
57. `sudo ss -tlnp | grep kata-api`
58. `sudo lsof -i :PORT`. `-t` shows only the PID.
59. `curl -s http://127.0.0.1:PORT/status`
60. `curl -sI ...`. The headers end with `\r`. Remove it with `tr -d '\r'`.
61. `curl -s -o /dev/null -w '%{http_code}\n'`
62. `curl -d 'version=2.4.1' URL`
63. `sudo ss -tnp`. Look for the remote address `192.168.29.2`.
64. The remote port is after the last `:` in the Peer column.
65. `nc -z -w 1 web02 PORT && echo PORT`, in a `for` loop.

## 14. SSH, scp and rsync

66. `ssh-keygen -t ed25519 -C ...`
67. `ssh-copy-id ops@web02`. The password is `ops123`.
68. `Host web`, `HostName`, `User`, `IdentityFile`. Test with `ssh -G web`.
69. `ssh web 'echo $SSH_CONNECTION'`. With double quotes, your own shell
    expands the variable. On your machine, the variable is empty.
70. `scp web:logs/app-web02.log work/`
71. `scp FILE web:uploads/`
72. `rsync -av --delete --dry-run project/docs/ web:docs/`. Then run it
    without `--dry-run`.
73. `PermitRootLogin`, `PasswordAuthentication`, `X11Forwarding`. Then
    `sudo sshd -t` and `sudo systemctl restart ssh`.

## 15. vim

74. `:%s/^debug = true$/debug = false/`, `/legacy` then `dd`,
    `:%s#http://#https://#g`, `G` then `o`, type the line, `Esc`, `:wq`.

## 16. cron

75. `crontab -e`. The time fields are `30 2 * * *`. Add
    `>> FILE 2>&1` at the end.
76. `*/15 8-17 * * 1-5`

## 17. Bash scripts and loops

77. `$#` is the number of arguments. Use `[[ -d $1 ]]`, `basename`,
    `date +%F` and `tar -czf OUT -C PARENT NAME`. Send errors to stderr
    with `>&2`.
78. `for f in inbox/*.txt; do mv -- "$f" "${f%.txt}.md"; done`
79. `while read -r name addr; do ...; done < "$1"`. Use `continue` for
    empty lines and comments. Use `ping -c 1 -W 1`, and send its output
    to `/dev/null`.
