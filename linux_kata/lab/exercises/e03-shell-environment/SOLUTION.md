# Solution: shell environment

## Part A

```bash
A=~/answers/e03
compgen -b | wc -l > $A/q1
compgen -c user | sort -u > $A/q2
type -t cd > $A/q3                      # builtin
command -v useradd > $A/q4              # /usr/sbin/useradd
ls /nonexistent; echo $? > $A/q5        # 2
source ~/practice/e03/app.env && echo "$PORT" > $A/q6
type ls > $A/q7                         # ls is aliased to `ls --color=auto'
```

```bash
type -a echo > $A/q12                   # echo is a shell builtin / echo is /usr/bin/echo ...
COLOR=blue; export SHAPE=round
bash -c 'echo "$COLOR-$SHAPE"' > $A/q13 # -round: COLOR is a shell variable, not in the environment
bash -c 'readonly API_URL=https://api.example.com; API_URL=x' 2> $A/q14
                                        # bash: line 1: API_URL: readonly variable
```

q7 must be run at your interactive prompt: scripts don't load aliases, so
there `type ls` says `ls is /usr/bin/ls`.

`bash app.env` would set `PORT` in a **child** shell that exits right away.
`source` runs the file in your own shell.

## Part B

```bash
chmod +x ~/practice/e03/bin/hello-kata   # it was not executable
cat >> ~/.bashrc <<'EOF'

# --- kata e03 ---
alias lt='ls -ltr'
export KATA_ENV=practice
export PATH="$PATH:$HOME/practice/e03/bin"
mkcd() { mkdir -p -- "$1" && cd -- "$1"; }
EOF
source ~/.bashrc
```

Test it in a fresh shell:

```bash
bash -ic 'type lt; echo $KATA_ENV; hello-kata; type -t mkcd'
```
