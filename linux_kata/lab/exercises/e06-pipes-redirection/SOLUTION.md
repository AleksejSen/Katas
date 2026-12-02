# Solution: pipes and redirection

```bash
cd ~/practice/e06
A=~/answers/e06

./noisy.sh > $A/q1                       # 1: stdout only
./noisy.sh 2> $A/q2                      # 2: stderr only
./noisy.sh > $A/q3 2>&1                  # 3: both (or: &> $A/q3)
./noisy.sh >> $A/q4 2>/dev/null          # 4: twice, appending
./noisy.sh >> $A/q4 2>/dev/null
./noisy.sh 2>&1 >/dev/null | wc -l > $A/q5   # 5: count stderr only

./report.sh | tee $A/q6 | tee -a all-reports.log   # 6

echo enabled=yes | sudo tee -a /etc/kata-e06.conf   # 7

xargs -d '\n' rm -v < cleanup.list       # 8 (or: tr '\n' '\0' < cleanup.list | xargs -0 rm -v)

cat > banner.txt << 'EOF'
Welcome to cloud-vm-01
Your files live in $HOME
Be nice.
EOF

diff <(ls dirA) <(ls dirB) > $A/q10      # 10

grep nomatch /etc/passwd | sort; echo $? > $A/q11      # 0
set -o pipefail
grep nomatch /etc/passwd | sort; echo $? >> $A/q11     # 1
set +o pipefail

bc <<< '2^20' > $A/q12                   # 12: 1048576

seq -s, 10 -2 0 > $A/q13                 # 13: 10,8,6,4,2,0

mkdir -p gen && touch gen/server{01..12}.log   # 14 (bash pads because of the 0 in 01)
seq -s+ 1 250 | bc > $A/q14              # 31375

comm -12 <(sort staff-hr.txt) <(sort staff-it.txt) > $A/q15   # 15: mia sara tom
xargs -I{} cp {} saved/ < backup.list    # 16
```

Why `sudo echo enabled=yes >> /etc/kata-e06.conf` fails: your (non-root)
shell opens the file for the `>>` before `sudo` even starts. `tee` opens
the file itself, and `sudo tee` runs as root.
