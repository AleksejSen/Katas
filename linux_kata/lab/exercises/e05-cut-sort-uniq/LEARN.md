# Learn: cut, sort, uniq, tr, paste, bc, wc, column, head, tail, less

These small tools each do one thing to **lines of text**. Chained with
pipes, they answer most "how many / which / top N" questions in seconds.
The classic pattern:

```bash
extract | sort | uniq -c | sort -rn | head
```

---

## 1. `cut`: select columns

```bash
cut -d, -f1 file.csv          # field 1, fields separated by ","
cut -d, -f1,4 file.csv        # fields 1 and 4
cut -d, -f2-4 file.csv        # fields 2 to 4
cut -d, -f3- file.csv         # field 3 to the end
cut -d: -f1,7 /etc/passwd     # username and shell
cut -d, -f2 --complement f    # everything EXCEPT field 2
cut -d, -f1,3 --output-delimiter=' | ' f
cut -c1-5 file                # characters 1 to 5 of every line
cut -c4-7 ids.txt             # characters 4 to 7
cut -c1,3,5 file              # characters 1, 3 and 5
cut -f2 file.tsv              # the default delimiter is TAB
```

Limits of `cut`: the delimiter is **one character**, and every occurrence
counts, so two spaces in a row make an empty field. For columns separated by
"any amount of whitespace" (like `ps` or `ls -l` output) use `awk '{print $2}'`.
Another option is to squeeze the spaces first with `tr -s ' '`.
It turns every run of spaces into one space (`tr` is covered in section 4):

```bash
$ echo 'a   b' | cut -d' ' -f2       # 3 spaces = empty fields 2 and 3
                                     # (prints an empty line)
$ echo 'a   b' | tr -s ' '
a b
$ echo 'a   b' | tr -s ' ' | cut -d' ' -f2
b
```

The same trick on real output:

```bash
ls -l | tr -s ' ' | cut -d' ' -f5,9    # size and name
```

## 2. `sort`

```bash
sort file             # alphabetical (by the locale's rules)
sort -r file          # reverse
sort -n file          # numeric: 2 before 10 (plain sort puts "10" before "2")
sort -h file          # human sizes: 512 < 12K < 3.5M < 1G
sort -V file          # version numbers: 1.9 < 1.10 < 2.0
sort -u file          # unique: drop duplicate lines
sort -f file          # ignore case
sort -M file          # month names: Jan < Feb < ...
sort -R file          # random shuffle (also: shuf)
sort -o out file      # write to a file (safe even if out == file)
sort -c file          # check if already sorted
```

### Sorting by a column: `-t` and `-k`

```bash
sort -t, -k4 file                 # by field 4 TO THE END OF THE LINE (careful)
sort -t, -k4,4 file               # by field 4 only
sort -t, -k4,4n file              # field 4, numerically
sort -t, -k4,4nr file             # field 4, numerically, highest first
sort -t, -k3,3 -k1,1 file         # by field 3, then by field 1 for ties
sort -t: -k3,3n /etc/passwd       # users by UID
sort -k2 file                     # fields separated by blanks (the default)
sort -t, -k2,2 -k4,4nr file       # dept A-Z, inside a dept salary high->low
```

`-k4,4` means "start at field 4, end at field 4". Without `,4` the key runs to
the end of the line, which gives surprising results. Options after the key
(`n`, `r`, `h`) apply to that key only.

**Locale:** in `en_US.UTF-8`, sort ignores punctuation and case in odd ways.
For byte-by-byte, predictable sorting use `LC_ALL=C sort`.

## 3. `uniq`: collapse duplicates

`uniq` only compares **adjacent** lines, so **sort first**.

```bash
sort file | uniq            # each line once (same as sort -u)
sort file | uniq -c         # prefix each line with its count
sort file | uniq -d         # only lines that occur more than once
sort file | uniq -u         # only lines that occur exactly once
sort file | uniq -i         # ignore case when comparing
uniq -f1 file               # skip the first field when comparing
```

### The top-N pattern

```bash
cut -d, -f2 staff.csv | sort | uniq -c | sort -rn          # count per value, most first
cut -d, -f2 staff.csv | sort | uniq -c | sort -rn | head -3 # top 3
```

`uniq -c` pads the count with spaces (`      7 Engineering`). That's fine
for reading. For further processing, `awk '{print $1}'` handles the padding.

## 4. `tr`: translate or delete characters

`tr` works on **characters** (not words) and reads **only stdin**.

```bash
tr 'a-z' 'A-Z' < file          # to upper case
tr '[:upper:]' '[:lower:]'     # to lower case (locale-aware classes)
tr ',' '\t' < a.csv > a.tsv    # comma -> TAB
tr ':' '\n' <<< "$PATH"        # one PATH entry per line
tr -d '\r' < win.txt           # delete carriage returns (Windows line endings)
tr -d '[:digit:]'              # delete all digits
tr -s ' '                      # squeeze runs of spaces into one
tr -s '\n'                     # remove empty lines
tr -cd '[:print:]\n'           # keep only printable chars (-c = complement)
tr ' ' '\n' < text | sort | uniq -c | sort -rn   # word frequency
```

Classes: `[:alpha:] [:digit:] [:alnum:] [:upper:] [:lower:] [:space:] [:punct:] [:print:]`.

## 5. `paste`: join files side by side

```bash
paste a.txt b.txt              # line 1 of a TAB line 1 of b, ...
paste -d' ' first.txt last.txt # separator: space
paste -d, a b c                # three files, comma-separated
paste -s file                  # all lines of the file into ONE line (TAB-separated)
paste -sd, file                # ... comma-separated: a,b,c
paste -sd+ nums | bc           # sum a column of numbers: 1+2+3 -> bc computes it
seq 1 10 | paste - - -         # three per row ("-" = stdin)
```

### `bc`: the calculator at the end of the pipe

`paste -sd+` only builds the text `1+2+3`. `bc` is the calculator that
reads an expression on stdin and prints the result:

```bash
$ echo '2+3*4' | bc
14
$ printf '10\n20\n12\n' | paste -sd+
10+20+12
$ printf '10\n20\n12\n' | paste -sd+ | bc
42
```

By default `bc` works with **whole numbers** and cuts off decimals (it does
not round). `-l` or `scale=N` gives you decimals:

```bash
echo '10/3' | bc               # 3
echo '10/3' | bc -l            # 3.33333333333333333333  (-l: 20 decimals + math library)
echo 'scale=2; 10/3' | bc      # 3.33  (scale = digits after the point)
echo '1.5 + 2.25' | bc         # 3.75  (+ - * keep the decimals they are given)
bc <<< '2^10'                  # 1024  (<<< feeds one string, no echo needed)
bc -l <<< 'sqrt(2)'            # 1.41421356237309504880
bc <<< 'obase=16; 255'         # FF   (decimal -> hex)
bc <<< 'ibase=16; FF'          # 255  (hex -> decimal, hex digits in UPPER case)
```

Average of column 4: build "total / count" and hand it to `bc`:

```bash
sum=$(tail -n +2 data.csv | cut -d, -f4 | paste -sd+)
n=$(tail -n +2 data.csv | wc -l)
bc <<< "scale=2; ($sum) / $n"
```

`bc` prints `0.5` as `.5`. For tidy output, awk can do the sum and the
formatting in one step (awk is e09):
`cut -d, -f4 f | awk '{s+=$1} END {printf "%.2f\n", s/NR}'`.
For whole numbers the shell can do the maths itself: `echo $((7 * 6))`.

## 6. `wc`: counting

```bash
wc -l file      # lines
wc -w file      # words
wc -c file      # bytes
wc -l < file    # only the number
```

## 7. `column`: pretty tables

```bash
column -t -s, employees.csv     # align CSV columns for reading
column -t -s$'\t' data.tsv      # TAB-separated (the $'...' makes a real TAB)
column -t -s: /etc/passwd       # any one-character separator
mount | column -t               # whitespace-separated output, re-aligned
column -t -s, -o ' | ' f.csv    # output separator between columns
column -t -s, -N a,b,c f.csv    # give the columns names (adds a header)
column -t -s, -R 4 f.csv        # right-align column 4 (numbers)
column -t -s, -J f.csv          # JSON output (needs -N for the keys)
seq 1 30 | column               # no -t: fill the screen width in columns, like ls
```

`-t` decides how wide each column must be by reading **all** the input first,
so it doesn't stream: on a huge file, look at a slice (`head -n 50 f | column -t -s,`).
Empty fields collapse in some versions (`a,,c` loses its middle column);
`sed 's/,,/, ,/g'` first if that matters.

## 8. `head` and `tail` on tables

The same tools as in e04, used for slicing sorted data:

```bash
head -n 1 data.csv                        # just the header
tail -n +2 data.csv                       # everything except the header
sort -t, -k4,4n data.csv | head -n 5      # the 5 smallest
sort -t, -k4,4n data.csv | tail -n 5      # the 5 largest (largest last)
sort -t, -k4,4nr data.csv | head -n 5     # the 5 largest (largest first)
head -n 20 data.csv | tail -n 10          # rows 11 to 20
(head -n1 data.csv; tail -n +2 data.csv | sort -t, -k4,4n)   # sorted, header on top
```

`( ... ; ... )` runs both commands in a subshell, and their outputs come out
one after the other on the same stdout, so you can pipe or redirect them
together: `( ... ) > sorted.csv`, `( ... ) | column -t -s,`.

Dates in `YYYY-MM-DD` form sort correctly as plain text, so
`sort -t, -k5,5 | tail -n 3` gives the 3 newest.

## 9. `less` for wide tables

Long lines wrap in the terminal and a table turns into noise. `less -S`
**chops** long lines instead: each row stays on one line and you scroll sideways.

```bash
column -t -s, servers.csv | less -S       # aligned and unwrapped
less -S +/srv-173 servers.csv             # open at the first match
less -N -S file                           # with line numbers
```

| Key | Action |
|---|---|
| `→` / `←` | scroll right / left half a screen |
| `/text` `n` `N` | search forward, next, previous |
| `g` / `G` | top / bottom |
| `-S` | toggle chopping **while in less** (type `-S` then Enter) |
| `&text` | show only matching lines (`&` + Enter shows all again) |
| `q` | quit |

In `less`, pressing `-` followed by an option letter toggles it on the fly,
so you can open a file normally and type `-S` when you notice it wraps.

## 10. More helpers worth knowing


```bash
nl file                 # number lines
rev file                # reverse each line's characters
shuf -n 3 file          # 3 random lines
fold -w 40 file         # wrap at 40 characters
expand / unexpand       # tabs <-> spaces
comm -12 a.sorted b.sorted   # lines in both sorted files (-23: only in a, -13: only in b)
join -t, a.csv b.csv    # join two sorted files on the first field (like SQL)
```

### Header lines

```bash
tail -n +2 data.csv | sort -t, -k4,4n         # skip the header
(head -n1 data.csv; tail -n +2 data.csv | sort -t, -k4,4n)   # keep it on top
```

## 11. Worked examples

```bash
# Users with a real login shell, sorted
cut -d: -f1,7 /etc/passwd | grep -v nologin | sort

# How many users use each shell?
cut -d: -f7 /etc/passwd | sort | uniq -c | sort -rn

# The 5 biggest files in /var/log (du output: size TAB name)
du -ah /var/log 2>/dev/null | sort -hr | head -5

# Total of column 4 of a CSV without the header
tail -n +2 data.csv | cut -d, -f4 | paste -sd+ | bc
```

## Cheat sheet

**`cut`**

| Command | Does |
|---|---|
| `cut -d, -f1,3` | fields 1 and 3, comma separated |
| `cut -f2-` | field 2 to end |
| `cut -c4-7` | characters 4–7 |
| `--complement` | everything except those |
| `--output-delimiter=X` | join output with X |

**`sort` and `uniq`**

| Command | Does |
|---|---|
| `sort -n` / `-h` / `-V` | numbers / sizes `2K` / versions |
| `sort -r` | reverse |
| `sort -u` | unique |
| `sort -f` | ignore case |
| `sort -t, -k3,3` | by field 3 |
| `sort -k4,4nr` | field 4, numeric, reversed |
| `LC_ALL=C sort` | byte order, fast |
| `uniq -c` | count duplicates (input sorted) |
| `uniq -d` / `-u` | only duplicated / only unique |
| `sort \| uniq -c \| sort -rn \| head` | top N most frequent |

**`tr`**

| Command | Does |
|---|---|
| `tr a-z A-Z` | uppercase |
| `tr -d '\r'` | delete CR (Windows line ends) |
| `tr -s ' '` | squeeze repeated spaces |
| `tr ',' '\t'` | commas to tabs |
| `tr ':' '\n'` | split onto lines |

**Combining and layout**

| Command | Does |
|---|---|
| `paste -d' ' a b` | join files side by side |
| `paste -sd+ \| bc` | sum a column |
| `bc -l` / `scale=2;` | decimals (bc is integer by default) |
| `bc <<< 'obase=16; 255'` | decimal to hex |
| `comm a b` | compare sorted files |
| `join a b` | join on common field |
| `column -t -s,` | align CSV as table |
| `column -o ' \| '` | output separator |
| `column -R 4` | right-align column 4 |
| `column -N a,b,c` | column names |
| `head -n1 f; tail -n +2 f \| sort` | sort but keep header |

**Wide output**

| Command | Does |
|---|---|
| `less -S` | no wrap, scroll with ← → |
| `less +/pat` | open at first match |
| `-S` inside less | toggle wrap |
