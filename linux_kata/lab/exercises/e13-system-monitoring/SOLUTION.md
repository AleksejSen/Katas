# Solution: system monitoring

```bash
A=~/answers/e13

uname -r                                         > $A/q1
nproc                                            > $A/q2
free -m | awk '/^Mem:/ {print $2}'               > $A/q3
df -T / | awk 'NR == 2 {print $2}'               > $A/q4
du -sk ~/practice/e13/data | cut -f1             > $A/q5
(cd ~/practice/e13/data && du -s * | sort -rn | head -n 3 | awk '{print $2}') > $A/q6
(. /etc/os-release && echo "$PRETTY_NAME")       > $A/q7

pgrep -x reportgen | sort -n                     > $A/q8
ps -o user= -C cruncher                          > $A/q9
ps -eo pid --sort=-%cpu --no-headers | head -n 1 > $A/q10
ps -o ppid= -C worker-a                          > $A/q11
pgrep -c -u e13svc                               > $A/q12
ps -o rss= -C memhog                             > $A/q13

sudo renice -n 15 -p "$(pgrep -x cruncher)"      # 14
sudo pkill -x reportgen                          # 15 (SIGTERM is the default)
pgrep -x reportgen || echo "all gone"
sudo kill -STOP "$(pgrep -x cruncher)"           # 16
ps -o stat= -C cruncher                          > $A/q16   # T
sudo kill -CONT "$(pgrep -x cruncher)"
sudo ls -l /proc/"$(pgrep -x memhog)"/fd         # 17: ... -> /var/tmp/kata-e13/memhog.lock
echo /var/tmp/kata-e13/memhog.lock               > $A/q17
```

Note: q12 is checked against the number of `e13svc` processes at check time,
so do task 15 first or count again afterwards.
