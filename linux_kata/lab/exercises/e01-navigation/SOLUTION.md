# Solution: navigation

```bash
A=~/answers/e01

# 1
cd ~/practice/e01/srv/app/releases/v1/assets/img/old
ls                                # treasure.txt
pwd > $A/q1

# 2
ls -A ~/practice/e01/project > $A/q2

# 3
cd ~/practice/e01/srv/app/shared/logs
ls -t | head -n1 > $A/q3          # ls -lt to see the dates

# 4
ls -S ~/practice/e01/data | head -n1 > $A/q4

# 5
ls -l /etc | grep -c '^d' > $A/q5
# or: find /etc -maxdepth 1 -mindepth 1 -type d | wc -l

# 6: v2 -> releases -> app, then down into shared/config
echo ../../shared/config > $A/q6
cd ~/practice/e01/srv/app/releases/v2 && cd ../../shared/config && pwd   # test it

# 7
stat -c %i ~/practice/e01/data/big.dat > $A/q7
# or: ls -i ~/practice/e01/data/big.dat | cut -d' ' -f1

# 8
readlink ~/practice/e01/srv/app/current > $A/q8
# ls -l shows it too: current -> releases/v3

# 9
tree -a ~/practice/e01/srv | tail -n1     # "N directories, M files": M is the answer
find ~/practice/e01/srv -type f | wc -l > $A/q9

# 10
mkdir -p ~/practice/e01/sandbox/a/b/c
touch ~/practice/e01/sandbox/a/b/c/here

# 11
cd ~/practice/e01/data
pushd ../srv/app/shared/config
pushd ../logs
dirs -v > $A/q11
popd; popd                        # back in data/

# 12
realpath ~/practice/e01/srv/app/current/bin/start > $A/q12   # or: readlink -f
```
