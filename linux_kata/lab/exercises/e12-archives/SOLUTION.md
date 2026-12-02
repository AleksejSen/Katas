# Solution: archives

```bash
cd ~/practice/e12
A=~/answers/e12

tar -cf project.tar project/                                              # 1
tar -czf project.tar.gz --exclude='project/logs' --exclude='*.tmp' project/   # 2
tar -cJf project.tar.xz project/                                          # 3

tar -tzf received.tar.gz > $A/q4                                          # 4
mkdir -p restore && tar -xzf received.tar.gz -C restore etc/app/app.conf  # 5
mkdir -p full && tar -xzf received.tar.gz -C full                         # 6
tar -xzOf received.tar.gz etc/app/version > $A/q7                         # 7

gzip -k big.log                                                           # 8
zgrep -c ERROR old.log.gz > $A/q9                                         # 9

gzip -t a.tar.gz; gzip -t b.tar.gz                                        # 10: b fails
echo b.tar.gz > $A/q10

zip -r docs.zip docs/                                                     # 11
unzip -Z1 bundle.zip | sort > $A/q12                                      # 12
unzip bundle.zip '*.csv' -d csv/                                          # 13
tar -rf project.tar extra.txt                                             # 14
tar -tf project.tar | tail -n 2

mkdir -p mirror && tar -cf - project | (cd mirror && tar -xf -)          # 15
tar -df site-backup.tar      # 16: site/css/style.css: Mod time differs / Size differs
echo site/css/style.css > $A/q16
```
