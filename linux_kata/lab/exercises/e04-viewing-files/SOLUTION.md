# Solution: viewing files

```bash
cd ~/practice/e04
A=~/answers/e04

head -n 15 app.log > $A/q1
tail -n 5 app.log > $A/q2
sed -n '100,110p' app.log > $A/q3          # or: head -n 110 app.log | tail -n 11
tail -n +995 app.log > $A/q4
wc -l < app.log > $A/q5
wc -c < app.log > $A/q6
grep -n 'checksum mismatch' app.log         # 637:...  (in less: /checksum mismatch, then =)
echo 637 > $A/q7
head -n 3 app.log | tac > $A/q8
cat -A config.ini | grep -n '\^I'           # 6:timeout^I= 30$
echo 6 > $A/q9
strings firmware.bin | grep FWVER           # FWVER=3.14.159
echo 3.14.159 > $A/q10
cat logs/*.log | wc -l > $A/q11             # wc -l logs/*.log shows the same in its "total" line
timeout 15 tail -f live.log | grep -m1 ALERT  # interactively: tail -f live.log, then Ctrl+C
echo X9Z4 > $A/q12
diff -u config.ini.bak config.ini > $A/q13
(cd downloads && sha256sum -c SHA256SUMS)    # tools.deb: FAILED
echo tools.deb > $A/q14
cmp a.bin b.bin                             # a.bin b.bin differ: byte 1501, line ...
echo 1501 > $A/q15
comm -23 users-2023.txt users-2024.txt > $A/q16
diff -rq site-old site-new > $A/q17
```
