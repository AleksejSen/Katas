# Solution: account lookups

```bash
A=~/answers/e11

compgen -u | sort                                              > $A/q1
compgen -g | wc -l                                             > $A/q2
id -u kate                                                     > $A/q3
id -nG kate | tr ' ' '\n' | sort                               > $A/q4
getent group e11devs | cut -d: -f4                             > $A/q5

gid=$(getent group e11ops | cut -d: -f3)
{ getent group e11ops | cut -d: -f4 | tr ',' '\n'
  getent passwd | awk -F: -v g="$gid" '$4 == g {print $1}'
} | grep -v '^$' | sort -u                                     > $A/q6

getent passwd leo | cut -d: -f6,7                              > $A/q7
getent passwd | awk -F: '$3 == 0 {print $1}'                   > $A/q8
getent passwd | awk -F: '$3 >= 1000 && $3 < 65534' | wc -l     > $A/q9
getent passwd 990 | cut -d: -f1                                > $A/q10
getent passwd | awk -F: '$7 ~ /(nologin|false)$/' | wc -l      > $A/q11
getent group sudo | cut -d: -f4                                > $A/q12
sudo passwd -S nina | awk '{print $2}'                         > $A/q13
getent passwd kate | cut -d: -f5 | cut -d, -f1                 > $A/q14
sudo chage -l kate | grep -i maximum | awk -F: '{print $2}'    > $A/q15
getent services ssh | awk '{print $2}' | cut -d/ -f1          > $A/q16
id -G kate | tr ' ' '\n' | sort -n                             > $A/q17
sudo -l -U leo                                                 # (root) NOPASSWD: /usr/bin/systemctl restart nginx
echo '/usr/bin/systemctl restart nginx'                        > $A/q18

# part 2
grep -v '^#' /etc/shells                                       > $A/q19
getent passwd | while IFS=: read -r user _ _ _ _ _ shell; do
    [[ -x $shell ]] || echo "$user"
done                                                           > $A/q20

sudo chsh -s /usr/bin/dash mia          # the path that /etc/shells lists
sudo usermod -s /bin/bash omar          # or: sudo chsh -s /bin/bash omar
sudo cp -rT /etc/skel /home/omar        # -T: copy the contents, also dot files
sudo chown -R omar:omar /home/omar
sudo chmod 750 /home/omar
sudo chfn -f "Omar Olsson" omar         # or: sudo usermod -c "Omar Olsson" omar
getent passwd omar                      # omar:x:2005:2005:Omar Olsson:/home/omar:/bin/bash
```
