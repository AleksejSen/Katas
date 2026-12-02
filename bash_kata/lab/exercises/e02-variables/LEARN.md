# Learn: variables

A variable is a name for a piece of text. Bash has (almost) only strings;
numbers are strings that arithmetic treats as numbers.

---

## 1. Setting and using

```bash
name=Ada                  # NO spaces around =
greeting="Hello there"    # quotes when the value has spaces
empty=                    # set, but empty
echo "$name"              # use it: $name
echo "${name}s"           # braces to separate from following text: Adas
unset name                # remove it
```

`name = Ada` runs a command called `name`. `name =Ada` and `name= Ada` are
wrong too (the last one runs `Ada` with `name` set to empty).

## 2. Quoting

| Quotes | What happens inside |
|--------|---------------------|
| `"double"` | `$var`, `$(cmd)`, `$((1+1))` are expanded; spaces kept |
| `'single'` | nothing is expanded: exactly what you typed |
| none | expanded, then **split at spaces** and **globbed** |

```bash
file="my report.txt"
touch $file               # WRONG: creates "my" and "report.txt"
touch "$file"             # right: one file
echo '$HOME'              # prints $HOME
echo "$HOME"              # prints /home/student
echo "cost: \$5"          # backslash escapes one character
```

Rule of thumb: **always** put double quotes around `$var` and `$(cmd)`,
unless you know you want splitting.

## 3. Environment variables

A normal variable belongs to the current shell. `export` copies it into
the **environment** that child processes inherit:

```bash
MY_VAR=1
bash -c 'echo "child: $MY_VAR"'     # child: (empty)
export MY_VAR
bash -c 'echo "child: $MY_VAR"'     # child: 1
export PATH="$HOME/bin:$PATH"       # extend PATH
DEBUG=1 ./script.sh                 # set only for this one command
env                                 # show the environment
printenv HOME                       # one variable
```

A child can never change its parent's variables. That is why `cd` in a
script does not move your interactive shell.

Common ones: `HOME`, `USER`, `PATH`, `PWD`, `SHELL`, `LANG`, `EDITOR`.

## 4. Special variables

| Var | Meaning |
|-----|---------|
| `$0` | script name |
| `$1` ... `$9`, `${10}` | positional arguments |
| `$#` | number of arguments |
| `"$@"` | all arguments, each one a separate word |
| `"$*"` | all arguments joined into one word |
| `$?` | exit status of the last command |
| `$$` | PID of this shell |
| `$!` | PID of the last background job |

## 5. Command substitution and arithmetic

```bash
today=$(date +%F)              # output of a command (old form: `date`)
files=$(ls | wc -l)
echo "$(whoami) has $files files"

x=17 y=5
echo $(( x + y ))              # 22    (no $ needed inside)
echo $(( x / y ))              # 3     integer division
echo $(( x % y ))              # 2     remainder
echo $(( x ** 2 ))             # 289   power
(( x++ ))                      # change x; also: x+=1, x*=2
(( x > 10 )) && echo big       # (( )) as a test: true if not 0
echo "scale=2; 17/5" | bc      # decimals need bc: 3.40
```

## 6. Default values

| Form | Gives |
|------|-------|
| `${v:-def}` | `$v`, or `def` if v is unset **or empty** (v unchanged) |
| `${v:=def}` | same, and also **assigns** def to v |
| `${v:?msg}` | `$v`, or prints `msg` and **exits** the script |
| `${v:+alt}` | `alt` if v is set and not empty, else nothing |

Without the colon (`${v-def}`), only *unset* counts; empty is kept.

```bash
name=${1:-Guest}                        # optional argument
: "${LOG_DIR:=/var/log/myapp}"          # set a default once (":" does nothing)
target=${1:?usage: deploy.sh HOST}      # required argument
echo "flags:${VERBOSE:+ -v}"            # " -v" only when VERBOSE is set
```

## 7. String operations (parameter expansion)

All of these run inside bash, with no extra process:

```bash
s="Hello World, Bash is Great"
echo "${#s}"            # 26             length
echo "${s:6:5}"         # World          substring: offset 6, 5 chars
echo "${s: -5}"         # Great          from the end (note the space)
echo "${s/Bash/Shell}"  # first match replaced
echo "${s//o/0}"        # all matches replaced: Hell0 W0rld...
echo "${s^^}"           # UPPERCASE
echo "${s,,}"           # lowercase
echo "${s^}"            # first letter upper
```

### Cutting prefixes and suffixes

`#` removes from the **front**, `%` from the **back**. One = shortest
match, two = longest match. The pattern is a glob.

```bash
p=/var/log/nginx/access.log.gz
echo "${p##*/}"         # access.log.gz   (longest "*/" from the front)
echo "${p%/*}"          # /var/log/nginx  (shortest "/*" from the back)
f=${p##*/}
echo "${f%.*}"          # access.log      (remove last extension)
echo "${f%%.*}"         # access          (remove all extensions)
echo "${f##*.}"         # gz              (last extension)
echo "${f#*.}"          # log.gz          (all extensions)
```

Memory aid: on a keyboard, `#` is left of `$`, `%` is right of it.

## 8. read: values from the user or a file

```bash
read -r name                     # one line from stdin
read -rp "Your name: " name      # with a prompt
read -rsp "Password: " pw        # silent
read -r a b rest <<< "1 2 3 4"   # split: a=1 b=2 rest="3 4"
```

## 9. declare

```bash
declare -i n=5       # integer: n+=2 does arithmetic
declare -r PI=3.14   # read-only (also: readonly PI)
declare -l low=ABC   # lowercase on assignment: abc
declare -p name      # show how a variable is defined
```

## Cheat sheet

| Want | Write |
|------|-------|
| set / use | `v=x` / `"$v"` |
| to children | `export v` |
| output of a command | `$(cmd)` |
| sum | `$(( a + b ))` |
| default | `${1:-def}`, assign `${v:=def}`, require `${1:?msg}` |
| length / substring | `${#v}` / `${v:off:len}` |
| replace | `${v/old/new}`, all: `${v//old/new}` |
| case | `${v^^}` / `${v,,}` |
| file / dir / ext | `${p##*/}` / `${p%/*}` / `${p##*.}` |

See also: `man bash`, section "Parameter Expansion".
