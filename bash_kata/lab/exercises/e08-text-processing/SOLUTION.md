# Solution: text processing

```bash
# q1.sh
awk '$3 == "ERROR"' app.log
echo "total: $(awk '$3 == "ERROR"' app.log | wc -l)"

# q2.sh
grep -ci warn app.log

# q3.sh
sed -e 's/localhost/db.internal/g' -e '/^#/d' -e '/^$/d' app.conf

# q4.sh
sed 3d app.conf

# q5.sh
awk -F, 'NR > 1 {print $1}' people.csv

# q6.sh
awk -F, 'NR > 1 && $2 > 30 {print $1, $3}' people.csv

# q7.sh
awk -F, 'NR > 1 {s += $4; n++} END {print s; printf "%.2f\n", s / n}' people.csv

# q8.sh
tail -n +2 people.csv | cut -d, -f3 | sort | uniq -c \
    | awk '{print $2, $1}' | sort -k2,2nr -k1,1

# q9.sh
awk '{print $1}' access.log | sort | uniq -c | sort -rn | head -n 3 | awk '{print $1, $2}'

# q10.sh
tr 'A-Z' 'a-z' | tr -s ' .,;:!?\n' '\n' | grep -v '^$' \
    | sort | uniq -c | sort -k1,1nr -k2,2 | awk '{print $2, $1}'

# q11.sh
awk '$3 == "ERROR" {print $2}' app.log | sort -u

# q12.sh
awk '{c[$9]++} END {for (s in c) print s ": " c[s]}' access.log | sort
```

## Why

- `grep -w ERROR` is not enough in q1: the word can appear in a message.
  Matching the **field** (awk `$3`) is exact.
- `sed` with several `-e` runs each command on every line in order. `d`
  deletes the line and starts the next one.
- `uniq` only merges **adjacent** duplicates, so it always comes after
  `sort`. `uniq -c` pads counts with spaces; `awk '{print $1, $2}'`
  normalises that.
- `sort -k2,2nr -k1,1`: first key field 2 only, numeric, reversed; ties by
  field 1 as text. `-k2` alone would mean "from field 2 to the end of the
  line".
- `for (s in c)` in awk visits keys in no fixed order, so sort afterwards.
