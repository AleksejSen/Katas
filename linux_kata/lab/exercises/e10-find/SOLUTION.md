# Solution: find

```bash
cd ~/practice/e10
A=~/answers/e10

find project -name '*.log' | sort                          > $A/q1
find project -iname 'readme*' | sort                       > $A/q2
find project -type d -name cache | sort                    > $A/q3
find project -size +1M | sort                              > $A/q4
find project -type f -mtime +30 | sort                             > $A/q5
find project -type f -mtime -2 | sort                              > $A/q6
find project -empty | sort                                 > $A/q7
find project -type f -perm -o+w | sort                     > $A/q8
find project -not -user student | sort                     > $A/q9
find project -name '*.bak'                                 # look first
find project -name '*.bak' -delete                         # 10
find project -name '*.log' -printf '%s\n' | awk '{s += $1} END {print s}' > $A/q11
find project -name '*.sh' -exec chmod +x {} +              # 12
find project -xtype l | sort                               > $A/q13
find project -name '*.conf' -exec grep -l SECRET {} + | sort > $A/q14
find project -type f -printf '%s %p\n' | sort -rn | head -n 3 > $A/q15
find project -maxdepth 1 -type f | sort                    > $A/q16
find project -path project/vendor -prune -o -name '*.py' -print | sort > $A/q17
find project -perm -4000 | sort                            > $A/q18
```
