# Learn: daily drill, the everyday commands

This guide is a short reference. It shows the commands that an admin uses
every day. Each section gives the most important forms. For the full
explanation, read the exercise in "(more in eNN)".

Use this guide in two steps:

1. Read a section, then do the tasks of that section.
2. On the next pass, do the tasks first. Read the guide only when you
   cannot continue.

---

## 1. Files and navigation (more in e01, e02)

```bash
pwd                         # show the current directory
cd /var/log                 # go to an absolute path
cd -                        # go back to the previous directory
cd                          # go to your home directory
ls -la                      # long list, including hidden files (names that start with .)
ls -A                       # all files except . and ..
ls -lh                      # sizes in K, M, G
ls -lt                      # newest first (-r: oldest first)
tree -L 2                   # directory tree, 2 levels
mkdir -p a/b/c              # make parent directories also; no error if they exist
mkdir -p work/{src,docs}    # brace expansion: work/src work/docs
touch file                  # make an empty file, or update its time
cp -a src dst               # copy all: recursive, keep mode, owner, timestamps, links
cp -r src dst               # copy recursive (new timestamps)
mv old new                  # move or rename
rm -r dir                   # remove a directory and its content (no undo!)
ln -s target linkname       # symbolic link; a relative target is relative to the link
readlink -f linkname        # show the full path that the link points to
stat file                   # size, mode, owner, the three timestamps
file file                   # the type of the content
```

Globs: `*` (any text), `?` (one character), `[abc]` (one of these).

## 2. Viewing files (more in e04)

```bash
cat file                    # show all
cat -A file                 # show hidden characters: ^I = TAB, ^M = \r, $ = end of line
less file                   # page through; /text searches, n = next, G = end, q = quit
less -N file                # with line numbers
head -n 15 file             # first 15 lines
tail -n 20 file             # last 20 lines
tail -n +995 file           # from line 995 to the end
tail -f file                # follow a file that grows; stop with Ctrl+C
sed -n '50,60p' file        # lines 50 to 60
wc -l < file                # number of lines, without the file name
wc -c < file                # number of bytes
diff -u old new > fix.patch # differences, unified format (exit status 1: different)
patch --dry-run file < fix.patch   # test the patch, do not change the file
patch file < fix.patch      # apply the patch to file
patch -R file < fix.patch   # undo the patch
```

`diff -u` marks removed lines with `-` and added lines with `+`.
`patch` reads this format and makes the same changes (more in e25).

## 3. find (more in e10)

```bash
find DIR -name '*.log'            # by name (quote the pattern!); -iname: ignore case
find DIR -type f                  # f = file, d = directory, l = link
find DIR -size +1M                # larger than 1 MiB (k, M, G); -size -10k: smaller
find DIR -mtime +30               # changed more than 30 days ago; -mtime -1: less than 1 day
find DIR -empty                   # empty files and empty directories
find DIR -user maria -perm -o+w   # owner maria, writable for others
find DIR -maxdepth 1              # do not go deeper than 1 level
find DIR -type f -empty -delete   # delete what matches (test without -delete first!)
find DIR -name '*.conf' -exec cp {} /backup/ \;   # one command for each file
find DIR -name '*.conf' -exec cp -t /backup/ {} + # one command for many files (faster)
find DIR -type f -printf '%T@ %p\n' | sort -n | tail -n 1   # newest file
find DIR -print0 | xargs -0 ls -l # safe with spaces in names
```

## 4. grep (more in e07)

```bash
grep ERROR file             # lines that contain ERROR
grep -i timeout file        # ignore uppercase/lowercase
grep -v '^#' file           # lines that do NOT match
grep -c ERROR file          # count the lines
grep -n ERROR file          # with line numbers
grep -w ok file             # whole word only
grep -o 'id=[0-9]*' file    # only the matching part
grep -A2 -B1 FATAL file     # 2 lines after, 1 line before (-C2: 2 lines on both sides)
grep -r db_password DIR     # recursive (hidden files too)
grep -rl db_password DIR    # only the file names
grep -r --include='*.conf' port DIR
grep -E 'error|fail' file   # extended regex: | + ? {} ()
grep -F 'a.b[1]' file       # fixed text, no regex
grep -oE '[[:alnum:]._-]+@[[:alnum:].-]+' file   # e-mail addresses
```

### IP addresses (more in e07)

```bash
grep -oE '([0-9]{1,3}\.){3}[0-9]{1,3}' log | sort -u    # every IPv4 address, each one time
grep -oE '([0-9]{1,3}\.){3}[0-9]{1,3}' log | sort | uniq -c | sort -rn | head -n 3   # top 3
grep -oE 'SRC=[0-9.]+' fw.log | cut -d= -f2             # only the address after SRC=
grep -wF 10.0.0.4 log                                   # exactly 10.0.0.4, not 10.0.0.40
grep -cwF 10.0.0.4 log                                  # count these lines
sort -V ips.txt                                         # addresses in numerical order
```

In a regex, `.` matches any character. Thus use `\.` in a regex, or `-F`
for fixed text. `-w` stops the match at the end of the address. The
simple pattern also finds `999.1.1.1` and parts of long version numbers
such as `2.4.1.7.3`.

## 5. Columns, sorting and counting (more in e05)

```bash
cut -d, -f2 file.csv          # field 2, separator ","
cut -d' ' -f1 access.log      # field 1, separator space
cut -d' ' -f2,5- access.log   # field 2 and from 5 to the end
cut -d, -f2 --complement f    # all fields, but not field 2
cut -c1-5 file                # characters 1 to 5
tr -s ' ' | cut -d' ' -f5     # many spaces: make them one space first
tail -n +2 file.csv           # skip the header line
head -n 20 f | tail -n 10     # lines 11 to 20
```

`cut` uses one character as the separator. Two spaces make an empty field.
For `ps` or `ls -l` output, use `tr -s ' '` first or `awk '{print $2}'`.

```bash
sort file                     # text order; -r reverse; -u unique; -f ignore case
sort -n                       # numbers; -h: human sizes (2K 1M); -V: versions
sort -t, -k4,4nr file.csv     # by field 4, numbers, highest first
sort -t, -k2,2 -k4,4nr f      # by field 2, then by field 4 for equal values
LC_ALL=C sort                 # byte order, fast and predictable
uniq -c                       # count equal ADJACENT lines (sort first!)
uniq -d                       # only lines that occur more than once; -u: only one time
wc -l < file                  # only the number of lines; -w words; -c bytes
```

`-k4,4` is "start at field 4, stop at field 4". Without `,4` the key
continues to the end of the line.

```bash
tr a-z A-Z                    # lowercase to uppercase
tr -d '\r'                    # delete characters (Windows line ends)
tr ':' '\n' <<< "$PATH"       # one item on each line
tr ',' '\t' < a.csv           # comma to TAB
paste a b                     # line 1 of a, TAB, line 1 of b ...
paste -sd, file               # all lines on one line: a,b,c
paste -sd+ nums | bc          # 1+2+3, then bc calculates it
bc -l <<< '10/3'              # decimals (bc uses whole numbers by default)
echo 'scale=2; 10/3' | bc     # 3.33
column -t -s,                 # align columns
command | tee file            # show on the screen AND write to a file (tee -a: append)
comm -12 a.sorted b.sorted    # lines in the two sorted files
```

The "top N" pipeline. Learn it by heart:

```bash
cut -d' ' -f1 access.log | sort | uniq -c | sort -rn | head -n 5
```

Sort a CSV file, but keep the header on top:

```bash
(head -n 1 f.csv; tail -n +2 f.csv | sort -t, -k4,4n)
```

## 6. sed (more in e08)

```bash
sed 's/old/new/' file          # replace the first match on each line
sed 's/old/new/g' file         # replace all matches
sed 's#http://#https://#g'     # other separator when the text has /
sed -i 's/a/b/g' file          # edit in place
sed -i.bak 's/a/b/g' file      # edit in place, keep file.bak
sed -n '5p' file               # print only line 5
sed -n '/ERROR/p' file         # print only lines that match
sed '/^#/d; /^$/d' file        # delete comments and empty lines
sed -nE 's/^([0-9]+) (.*)/\2 \1/p'   # -E: capture groups ( ), use them with \1 \2
```

## 7. awk (more in e09)

awk splits each line into fields: `$1`, `$2` ... `$NF` (the last field).
`NR` is the line number.

```bash
awk '{print $1, $7}' access.log            # fields 1 and 7
awk -F, '{print $2}' file.csv              # separator ","
awk '$9 == 500' access.log                 # lines where field 9 is 500
awk '$9 == 500 {print $1}' access.log      # pattern + action
awk '{s += $10} END {print s}' file        # sum
awk '{s += $3; n++} END {printf "%.2f\n", s / n}' file   # average
awk -F, '{t[$2] += $4} END {for (k in t) print k, t[k]}' file.csv   # sum for each group
awk 'NR > 1' file.csv                      # skip the header
```

Without awk (see section 5): `paste -sd+` joins the lines with `+`, and `bc` calculates the result.

```bash
cut -d' ' -f10 access.log | paste -sd+ | bc     # sum of field 10
```

## 8. Pipes and redirection (more in e06)

```bash
cmd > file          # stdout to a file (replace)
cmd >> file         # stdout to a file (append)
cmd 2> file         # stderr to a file
cmd > file 2>&1     # both to the same file (the order is important)
cmd &> file         # the same, short bash form
cmd 2>&1 >/dev/null | wc -l   # only stderr goes into the pipe
cmd > /dev/null     # discard the output
a | b               # stdout of a is the input of b
cmd1 && cmd2        # cmd2 only if cmd1 is successful
cmd1 || cmd2        # cmd2 only if cmd1 fails
x=$(cmd)            # the output of a command in a variable
diff <(sort a) <(sort b)      # the output of a command as a file
cat <<'EOF' > file  # here-doc: write lines into a file
line 1
EOF
```

## 9. Archives (more in e12)

```bash
tar -czf out.tar.gz DIR             # c = create, z = gzip, f = file name
tar -czf out.tar.gz --exclude='*.log' DIR
tar -tzf out.tar.gz                 # t = list the content
tar -xzf out.tar.gz                 # x = extract here
tar -xzf out.tar.gz -C /tmp         # extract into /tmp
tar -xzf out.tar.gz path/in/archive # extract only one member
tar -xzf out.tar.gz -C /tmp path/in/archive  # -C before the member: tar reads options in sequence
tar -xzf out.tar.gz --strip-components=2 -C /tmp path/in/archive  # result: /tmp/archive, not /tmp/path/in/archive
tar -czf out.tar.gz -C /parent name # archive paths start with name/
gzip -k file / gunzip file.gz       # -k: keep the original
zcat file.gz / zgrep text file.gz   # read without extracting
zcat -f log*                        # -f: also reads files that are not compressed
zip -r out.zip DIR / unzip -l out.zip / unzip out.zip -d DIR
```

## 10. Users, groups and permissions (more in e11, challenges 01 and 02, e23)

```bash
id maria / groups maria / whoami
getent passwd maria                 # the passwd line: name:x:uid:gid:comment:home:shell
getent group webdev                 # the group line, with its members
sudo groupadd webdev
sudo useradd -m -s /bin/bash -G webdev maria   # -m: home, -s: shell, -G: extra groups
sudo passwd maria                   # set a password (or: echo 'maria:pw' | sudo chpasswd)
sudo usermod -aG adm tom            # ADD a group. Without -a, tom loses all other extra groups!
sudo usermod -L contractor          # lock (or passwd -l); -U unlocks
sudo passwd -S maria                # status: P = password, L = locked, NP = no password
sudo chage -M 90 maria              # password expires after max. 90 days; chage -l shows it
sudo userdel -r intern              # delete the user AND the home directory
sudo chown maria:webdev DIR         # owner and group; -R: recursive
sudo chgrp webdev DIR
chmod 750 file                      # rwx r-x ---  (r = 4, w = 2, x = 1)
chmod u=rwx,g=rx,o= file            # the same in symbolic form
chmod g+s DIR                       # setgid: new files in DIR get the group of DIR
chmod 2770 DIR                      # setgid + rwxrwx---
umask                               # default permissions that new files do not get
```

## 11. Processes and the system (more in e13, e00)

```bash
ps aux                              # all processes
ps -eo pid,user,rss,%cpu,comm --sort=-rss | head   # largest memory first (-%cpu: CPU)
pgrep -a name                       # PIDs and command lines by name
kill PID                            # ask the process to stop (SIGTERM)
kill -9 PID                         # force (SIGKILL), only when kill does not work
pkill -x name                       # kill by exact name
top / htop                          # live view; in top: M = sort by memory, P = CPU, q = quit
cmd &  / jobs / fg / bg / Ctrl+Z    # background jobs
nohup cmd > out.log 2>&1 &          # continues after logout
df -h                               # free space for each file system
du -sh DIR/* | sort -rh             # size of each item, largest first
free -h / uptime / nproc            # memory, load, number of CPUs
```

## 12. Services and logs (more in e15, e17, e18)

```bash
systemctl status nginx              # state and the last log lines
sudo systemctl start|stop|restart|reload nginx
sudo systemctl enable nginx         # start at boot (enable --now: also start now)
systemctl is-active nginx / systemctl is-enabled nginx
systemctl --failed                  # units that failed
journalctl -u nginx                 # the log of one unit
journalctl -u nginx -n 50 -f        # last 50 lines, then follow
journalctl -u nginx -p err          # priority err and higher (emerg alert crit err)
journalctl -u nginx --since '1 hour ago'
journalctl -u nginx -o cat          # only the message text
journalctl -b -p warning            # this boot, warnings and higher
ls /var/log                         # text logs: syslog, auth.log, nginx/ ...
zgrep ' 404 ' access.log.2.gz       # search a rotated log without extracting
zcat -f access.log* | ...           # all rotated logs together
tail -f /var/log/syslog | grep --line-buffered ERROR
```

Journal priorities, from high to low: `emerg` 0, `alert` 1, `crit` 2,
`err` 3, `warning` 4, `notice` 5, `info` 6, `debug` 7. `-p err` shows 0
to 3.

## 13. Network and network activity (more in e14, e19, e24)

```bash
ip -br addr                         # addresses of all interfaces, short
ip route                            # routes; "default via X" = the gateway
cat /etc/resolv.conf                # DNS servers
getent hosts web02                  # name to address (uses /etc/hosts and DNS)
ping -c 3 web02                     # 3 packets, then the summary
sudo ss -tlnp                       # TCP sockets that LISTEN, numbers, with the process
sudo ss -ulnp                       # the same for UDP
sudo ss -tnp                        # TCP connections (ESTAB ...) with the process
ss -tn state established dst 10.0.0.5     # filter: state and remote address
ss -tn '( dport = :443 )'           # filter: remote port 443
sudo lsof -i :8080                  # which process uses port 8080
sudo lsof -t -i TCP:8080 -s TCP:LISTEN    # only the PID of the listener
nc -zv web02 22                     # is the TCP port open? -w 1: timeout 1 second
curl http://host:port/path          # GET, the body
curl -s ...                         # silent: no progress bar
curl -I URL                         # only the headers (HEAD request)
curl -i URL                         # headers and body
curl -s -o /dev/null -w '%{http_code}\n' URL   # only the status code
curl -d 'a=1&b=2' URL               # POST a form
curl -H 'Content-Type: application/json' -d '{"a":1}' URL   # POST JSON
curl -L URL                         # follow redirects
curl -O URL                         # save with the remote file name
curl -fsS URL                       # for scripts: fail on HTTP errors, show only errors
```

`ss` columns: `State Recv-Q Send-Q Local:Port Peer:Port Process`. With
`state ...` in the filter, ss does not show the State column.

## 14. SSH, scp and rsync (more in e22)

```bash
ssh-keygen -t ed25519 -C 'me@host'  # key pair in ~/.ssh/id_ed25519 and .pub
ssh-copy-id user@host               # put your public key in ~/.ssh/authorized_keys there
ssh user@host                       # log in
ssh user@host 'df -h'               # run one command; single quotes: the REMOTE shell expands
ssh -p 2222 user@host               # other port
scp file user@host:dir/             # copy to the remote host (path relative to the remote home)
scp user@host:dir/file .            # copy from the remote host
scp -r dir user@host:               # copy a directory
rsync -av --delete --dry-run src/ host:dst/   # show what changes; then run without --dry-run
```

`rsync src/ dst/`: the `/` at the end of `src/` copies the CONTENT of
src. Without it, rsync makes `dst/src/`.

`~/.ssh/config`:

```
Host web
    HostName web02
    User ops
    IdentityFile ~/.ssh/id_ed25519
```

Then `ssh web`, `scp file web:`, `rsync -a dir/ web:dir/` all use these
settings. `ssh -G web` shows the settings that ssh will use.

Server settings: put a drop-in file in `/etc/ssh/sshd_config.d/NAME.conf`.

```
PermitRootLogin no
PasswordAuthentication no
X11Forwarding no
```

Then do `sudo sshd -t` (test the syntax) before
`sudo systemctl restart ssh`. `sudo sshd -T` shows the values that sshd
uses. Keep your current session open until you know that a new login
works.

## 15. vim (more in vim-kata)

vim has modes. Normal mode is for commands, Insert mode is for text.
Push `Esc` to go back to Normal mode.

| Keys | Action |
|------|--------|
| `i` / `a` / `o` | insert before the cursor / after it / on a new line below |
| `Esc` | back to Normal mode |
| `:w` / `:q` / `:wq` / `:q!` | save / quit / save and quit / quit without saving |
| `h j k l` | left, down, up, right |
| `gg` / `G` / `:42` | first line / last line / line 42 |
| `0` / `$` / `w` / `b` | start of line / end of line / next word / previous word |
| `/text` then `n` / `N` | search, next match, previous match |
| `dd` / `yy` / `p` | delete line / copy line / paste below |
| `x` / `cw` / `r` | delete character / change word / replace one character |
| `u` / `Ctrl+R` | undo / redo |
| `:%s/old/new/g` | replace in all lines (`:s/...` only the current line) |
| `:g/text/d` | delete all lines that contain text |

## 16. cron (more in challenge 08, e28)

```bash
crontab -e                          # edit your jobs
crontab -l                          # show your jobs
sudo crontab -u maria -l            # the jobs of another user
```

A line has 5 time fields and the command:

```
# min  hour  day-of-month  month  day-of-week   command
  30   2     *             *      *             ~/bin/backup.sh >> ~/backup.log 2>&1
  */15 8-17  *             *      1-5           ~/bin/check.sh
```

`*` = all, `*/15` = every 15, `8-17` = 8 to 17, `1,3,5` = list. Day of
week: 0 or 7 = Sunday, 1 = Monday. cron has a small `PATH` and no
terminal. Thus use full paths and send the output to a file.

## 17. Bash scripts and loops (more in e26, e27, e28)

```bash
#!/bin/bash                          # first line; then: chmod +x script.sh
name="value"                         # no spaces around =
echo "$name ${name}s"                # always quote variables
"$1" "$2" "$#" "$@"                  # arguments, number of arguments, all arguments
$?                                   # exit status of the last command (0 = OK)
echo "error" >&2; exit 1             # message to stderr, then stop with a status

if [[ -f $f ]]; then ...; elif [[ -d $f ]]; then ...; else ...; fi
#   -f file   -d directory   -e exists   -s not empty   -x executable
#   -z "$s" empty text   == text match (with globs: == *.log)
#   (( n > 5 )) numbers

for f in *.txt; do mv -- "$f" "${f%.txt}.md"; done   # ${f%.txt}: remove .txt at the end
for i in {1..5}; do echo "$i"; done
for ((i = 1; i <= 5; i++)); do echo "$i"; done
while read -r a b; do echo "$a / $b"; done < file   # one line for each loop
[[ -z $a || $a == \#* ]] && continue                  # skip empty lines and comments

case $f in
    *.log) echo log ;;
    *.tar.gz|*.tgz) echo archive ;;
    *) echo other ;;
esac

backup() { local dir=$1; tar -czf "$dir.tar.gz" "$dir"; }   # function
```

Useful parts: `$(date +%F)` = 2026-12-08, `basename /a/b` = b,
`dirname /a/b` = /a, `realpath dir` = the full path.
