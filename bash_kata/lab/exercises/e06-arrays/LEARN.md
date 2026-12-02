# Learn: arrays

A normal variable holds one string. An **array** holds a list of strings
(indexed by number), and an **associative array** holds key → value pairs.
Both keep items with spaces intact, which plain strings can't do.

---

## 1. Indexed arrays

```bash
nums=(10 20 30 40 50)          # create
hosts=(web-01 "db primary")    # quote items with spaces
empty=()                       # empty array
files=(*.log)                  # from a glob
nums=({1..10})                 # from brace expansion

echo "${nums[0]}"              # 10    first (indexes start at 0)
echo "${nums[2]}"              # 30
echo "${nums[-1]}"             # 50    last
echo "${#nums[@]}"             # 5     number of elements
echo "${nums[@]}"              # all elements
echo "${!nums[@]}"             # all indexes: 0 1 2 3 4
```

The braces are required: `$nums[0]` is `$nums` (the first element)
followed by the text `[0]`.

## 2. "${arr[@]}" vs ${arr[*]}

```bash
hosts=(web-01 "db primary")
for h in "${hosts[@]}"; do echo "[$h]"; done   # [web-01] [db primary]
for h in ${hosts[@]};   do echo "[$h]"; done   # [web-01] [db] [primary]  WRONG
echo "${hosts[*]}"                             # "web-01 db primary" (one string)
(IFS=,; echo "${hosts[*]}")                    # web-01,db primary   (join)
```

| Form | Gives |
|------|-------|
| `"${arr[@]}"` | each element as its own word: use this to loop or pass on |
| `"${arr[*]}"` | all elements joined into one string (by the first char of `IFS`) |
| unquoted | split at spaces and globbed: almost always a bug |

## 3. Changing arrays

```bash
colors=()
colors+=(red)                  # append one
colors+=(green blue)           # append several
colors[5]=purple               # set index 5 (gaps are allowed)
unset 'colors[1]'              # remove one element (index stays empty)
unset colors                   # remove the whole array
colors=("${colors[@]}")        # re-pack: indexes 0,1,2... again
```

`colors+=red` (without parentheses) appends text to **element 0**, not a
new element.

Bash arrays are **sparse**: after `unset 'a[2]'` the indexes are `0 1 3 4`.
Loop over `"${a[@]}"` or `"${!a[@]}"`, not `0..len-1`.

## 4. Slices and transformations

```bash
nums=({1..10})
echo "${nums[@]:2:4}"          # 3 4 5 6    from index 2, 4 elements
echo "${nums[@]:7}"            # 8 9 10     from index 7 to the end
echo "${nums[@]: -2}"          # 9 10       last two (space before -)

files=(a.txt b.txt)
echo "${files[@]%.txt}"        # a b        expansion on every element
echo "${files[@]/#/backup/}"   # backup/a.txt backup/b.txt  (prefix)
echo "${files[@]^^}"           # A.TXT B.TXT
```

## 5. Reading into arrays

```bash
mapfile -t lines < file.txt          # one element per line (-t: drop \n)
readarray -t lines < file.txt        # same command, other name
mapfile -t users < <(cut -d: -f1 /etc/passwd)   # from a command
read -ra words <<< "a b c"           # split one line into words
IFS=, read -ra fields <<< "x,y,z"    # split at commas
args=("$@")                          # the script's arguments
```

Avoid `arr=($(cmd))`: it splits at every space and expands globs. Use
`mapfile` for lines and `read -ra` for words.

## 6. Searching and sorting

```bash
contains() {                         # exact match, safe with spaces
    local item want=$1; shift
    for item in "$@"; do [[ $item == "$want" ]] && return 0; done
    return 1
}
contains "db primary" "${hosts[@]}" && echo found

mapfile -t sorted < <(printf '%s\n' "${nums[@]}" | sort -n)   # sort
mapfile -t uniq   < <(printf '%s\n' "${list[@]}" | sort -u)   # dedupe
```

`printf '%s\n' "${arr[@]}"` prints one element per line: the bridge from
arrays to `sort`, `grep`, `uniq` and friends.

## 7. Associative arrays

Keys are strings. They **must** be declared first:

```bash
declare -A owner                     # required!
owner[nginx]=alice
owner["log shipper"]=dave
declare -A port=([http]=80 [https]=443 [ssh]=22)

echo "${owner[nginx]}"               # alice
echo "${owner[mysql]:-unknown}"      # default for a missing key
echo "${#port[@]}"                   # 3
echo "${!port[@]}"                   # keys (in no particular order)
[[ -v owner[nginx] ]] && echo "has nginx"   # key exists? (bash 4.2+)
unset 'owner[nginx]'

for svc in "${!port[@]}"; do         # loop over keys
    echo "$svc -> ${port[$svc]}"
done
```

Without `declare -A`, `owner[nginx]=alice` creates an **indexed** array:
`nginx` is evaluated as arithmetic (0), and every key overwrites index 0.

Typical use: counting.

```bash
declare -A count
while read -r ip _; do (( count[$ip]++ )); done < access.log
for ip in "${!count[@]}"; do echo "${count[$ip]} $ip"; done | sort -rn
```

## 8. Merging and copying

```bash
c=("${a[@]}" "${b[@]}")      # merge
copy=("${a[@]}")             # copy (indexes re-packed)
```

## Cheat sheet

| Want | Write |
|------|-------|
| create | `a=(x "y z")`, `declare -A m` |
| element / last | `${a[0]}` / `${a[-1]}` |
| all (loop) | `"${a[@]}"` |
| count / indexes | `${#a[@]}` / `${!a[@]}` |
| append | `a+=(new)` |
| remove | `unset 'a[i]'` |
| slice | `${a[@]:start:len}` |
| lines of a file | `mapfile -t a < file` |
| words of a string | `read -ra a <<< "$s"` |
| one per line | `printf '%s\n' "${a[@]}"` |
| map lookup with default | `${m[$k]:-none}` |

See also: `man bash`, section "Arrays"; `help mapfile`.
