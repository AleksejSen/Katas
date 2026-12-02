# Learn: sed, the stream editor

`sed` reads input line by line, applies a small script to each line, and
prints the result. With `-i` it rewrites the file. It's the standard way to
change config files in scripts, Dockerfiles and automation.

```bash
sed 'SCRIPT' file          # print the edited file (file is unchanged)
cmd | sed 'SCRIPT'         # edit a stream
sed -i 'SCRIPT' file       # edit the file in place
```

---

## 1. Substitute: `s/old/new/flags`

```bash
sed 's/cat/dog/' f          # replace the FIRST "cat" on each line
sed 's/cat/dog/g' f         # replace ALL (g = global)
sed 's/cat/dog/2' f         # only the 2nd occurrence on each line
sed 's/cat/dog/2g' f        # the 2nd and all after it
sed 's/cat/dog/I' f         # ignore case (GNU)
sed 's/cat/dog/gw out' f    # also write changed lines to a file
sed -n 's/cat/dog/p' f      # print ONLY lines where a substitution happened
```

### Any delimiter

The character after `s` is the delimiter. With paths, use `|`, `#` or `,`
so you don't have to escape every `/`:

```bash
sed 's/\/var\/www/\/srv\/www/g' f     # unreadable
sed 's|/var/www|/srv/www|g' f         # same thing
sed 's#/var/www#/srv/www#g' f
```

### Special things in the replacement

| In the replacement | Means |
|--------------------|-------|
| `&` | the whole match: `s/[0-9]+/<&>/` wraps numbers |
| `\1` .. `\9` | capture groups from `( )` in the pattern |
| `\U` / `\L` | upper/lower-case what follows (GNU) |
| `\u` / `\l` | upper/lower-case the next character |
| `\E` | end `\U` / `\L` |
| `\n` | newline |
| `\&`, `\/` | a literal `&` or `/` |

```bash
sed -E 's/.*/\U&/' lines.txt                  # Everything to upper
sed -E 's/.*/\L&/' lines.txt                  # Everything to lover
sed -E 's/^([^,]+), (.+)$/\2 \1/' names.txt   # "Torvalds, Linus" -> "Linus Torvalds"
sed -E 's/([0-9]+)ms/\1 ms/g' f               # 12ms -> 12 ms
sed 's/^debug = true/# &/' f                  # comment out a line (& = the matched text)
sed -E 's/^([a-z_]+)=/\U\1\E=/' env           # key=value -> KEY=value
sed -E 's/(.*)/"\1"/' f                       # quote every line
```

## 2. Regex dialects

`sed` uses **basic** regex by default: `+ ? ( ) { } |` must be escaped to be
special. `sed -E` (or `-r`) switches to **extended** regex, where they work
as written. **Use `-E`** whenever you need groups.

```bash
sed 's/\(a\+\)/[\1]/'   f     # basic
sed -E 's/(a+)/[\1]/'   f     # extended: same thing, readable
```

All of `^ $ . * [ ] [^ ] \s \w \b` work as in grep (see e07).

## 3. Addresses: which lines to touch

Put an address before a command to limit it:

| Address | Lines |
|---------|-------|
| `5` | line 5 |
| `$` | the last line |
| `5,10` | lines 5 to 10 |
| `5,$` | line 5 to the end |
| `/regex/` | lines matching the regex |
| `/start/,/end/` | from a line matching start to the next matching end |
| `5,+3` | line 5 and the 3 after it |
| `0~2` / `1~2` | every even / odd line (GNU) |
| `addr!` | every line NOT matching addr |

```bash
sed -n '5,10p' f                     # print lines 5-10 (-n: no automatic printing)
sed -n '$p' f                        # last line
sed -n '/BEGIN/,/END/p' cert.txt     # a block
sed '/^\[limits\]/,/^\[/ s/=.*/= 0/' f   # substitute only inside one INI section
sed '/^#/!s/foo/bar/' f              # substitute on lines that are NOT comments
sed '3q' f                           # print 3 lines and quit (like head -3)
```

## 4. Commands

| Command | Does |
|---------|------|
| `p` | print the line (use with `-n`) |
| `d` | delete the line |
| `s` | substitute |
| `a text` | append a line **after** |
| `i text` | insert a line **before** |
| `c text` | change (replace) the whole line |
| `q` | quit |
| `=` | print the line number |
| `r file` | read a file in after this line |
| `y/abc/xyz/` | translate characters (like `tr`) |

```bash
sed '1,3d' f                         # delete lines 1-3 (drop a header)
sed '$d' f                           # delete the last line
sed '/^\s*#/d; /^\s*$/d' f           # drop comments and blank lines
sed '/^$/d' f                        # drop empty lines
sed '/^\[limits\]/a max_conn = 100' f      # add a line after [limits]
sed '/^\[limits\]/i # limits section' f    # add a line before
sed '1i #!/bin/bash' f               # insert at the very top
sed '$a # end of file' f             # append at the very end
sed '/^port/c port = 9090' f         # replace the whole matching line
sed -n '/ERROR/=' f                  # line numbers of matches
sed '/ERROR/q' f                     # print up to the first ERROR, then stop
```

Several commands: separate with `;` or use `-e` for each.

```bash
sed -e 's/a/b/' -e '/^$/d' f
sed 's/a/b/; /^$/d' f
sed -f script.sed f                  # commands from a file
```

## 5. In-place editing: `-i`

```bash
sed -i 's/8080/9090/' site.conf          # edit the file, no backup
sed -i.bak 's/8080/9090/' site.conf      # backup as site.conf.bak first
sed -i 's|http://|https://|g' site/*.html   # many files at once
sed -i 's/\r$//' dos.sh                   # Windows line endings -> Unix
find . -name '*.conf' -exec sed -i 's/old/new/g' {} +   # whole tree
```

Good habit: run without `-i` first and look at the output (or pipe it into
`diff`). Add `-i` only when the output is right.

```bash
sed 's/8080/9090/' site.conf | diff site.conf -
```

On macOS/BSD, `-i` requires an argument: `sed -i '' 's/a/b/' f`.

`-i` writes a new file and renames it over the old one, so the inode
changes. Hard links break, and a program that keeps the file open still sees
the old content.

## 6. Recipes

```bash
sed -n '10,20p' f                    # lines 10-20
sed -n '/start/,/stop/p' f           # a block
sed 's/^[ \t]*//' f                  # trim leading whitespace
sed 's/[ \t]*$//' f                  # trim trailing whitespace
sed 's/^/    /' f                    # indent every line
sed '=' f | sed 'N; s/\n/ /'         # number lines
sed -E 's/(password=).*/\1*****/' f  # mask secrets
sed -i '/^PermitRootLogin/c PermitRootLogin no' /etc/ssh/sshd_config
sed -i 's/^#\?\(PasswordAuthentication\).*/\1 no/' /etc/ssh/sshd_config
```

## Cheat sheet

**Substitute**

| Command | Does |
|---|---|
| `s/a/b/` | first a on each line |
| `s/a/b/g` | every a |
| `s/a/b/2` | second a |
| `s\|/x\|/y\|g` | other delimiter for paths |
| `&` | the whole match |
| `\1` | first group |
| `\U` / `\L` | upper / lower case after this |
| `sed -E` | `( ) + ? \|` without backslash |

**Addresses**

| Address | Selects |
|---|---|
| `5` | line 5 |
| `5,10` | lines 5–10 |
| `$` | last line |
| `/re/` | lines matching re |
| `/a/,/b/` | from a to b |
| `addr!` | lines NOT matching addr |

**Commands**

| Command | Does |
|---|---|
| `sed -n '5,10p'` | print lines 5–10 |
| `sed '1,3d'` | delete lines 1–3 |
| `sed '/^#/d'` | delete comments |
| `/re/a text` | line after |
| `/re/i text` | line before |
| `/re/c text` | replace line |
| `q` | quit |
| `=` | print line number |
| `r file` | insert file |
| `y/abc/xyz/` | translate characters |

**Running**

| Command | Does |
|---|---|
| `sed -i` | edit file in place |
| `sed -i.bak` | in place, keep backup |
| `-e a -e b` | several commands |
| `-f script` | commands from file |
| `sed 's/\r$//'` | remove CR line ends |
| `sed ... f \| diff f -` | preview changes |
