# Solution: grep

```bash
cd ~/practice/e07
A=~/answers/e07

grep ERROR server.log                         > $A/q1
grep -ci timeout server.log                   > $A/q2
grep -vE 'INFO|DEBUG' server.log              > $A/q3
grep -n panic server.log                      > $A/q4
grep -w fail server.log                       > $A/q5
grep -oE '([0-9]{1,3}\.){3}[0-9]{1,3}' server.log | sort -u > $A/q6
grep -A 3 Traceback server.log                > $A/q7
grep -F '[cache.*]' server.log                > $A/q8
grep -vE '^\s*(#|$)' nginx.conf               > $A/q9
grep -oE '[[:alnum:]._%+-]+@[[:alnum:].-]+\.[a-z]{2,}' contacts.txt | sort -u > $A/q10
grep -rl TODO src | sort                      > $A/q11
grep -rni --include='*.py' password src       > $A/q12
grep -cE '" 5[0-9]{2} ' access.log            > $A/q13
grep -rl cloud-vm-01 /etc 2>/dev/null | sort  > $A/q14
grep -Ff blocklist.txt server.log             > $A/q15
grep -rL TODO src | sort                      > $A/q16
grep -C 1 panic server.log                    > $A/q17
grep -m 2 WARN server.log                     > $A/q18
```

For q8, try `grep '[cache.*]' server.log | wc -l`. The brackets make a
character class, so almost every line matches.
