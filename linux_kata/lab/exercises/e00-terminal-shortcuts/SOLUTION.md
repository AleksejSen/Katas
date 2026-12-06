# Solution: terminal shortcuts

## B1: the fixed command

```bash
echo "shortcuts are fast" > ~/practice/e00/done.txt
```

Fixes: `ehco`→`echo` (cursor after `h`, `Ctrl+T`), `shotrcuts`→`shortcuts`,
`aer`→`are`, `fats`→`fast`, `practcie`→`practice`.

## B2: history search

```bash
history -r          # load the lines added to ~/.bash_history
# Ctrl+R, type: vault   -> shows the command
grep vault ~/.bash_history
echo 7351 > ~/answers/e00/vault
```

## B3: background job

```bash
sleep 4242          # then Ctrl+Z
bg
jobs                # [1]+ Running   sleep 4242 &
kata check e0
kill %1
```

## B4: history settings

```bash
echo 'HISTSIZE=10000' >> ~/.bashrc                 # a later line wins (or edit the existing one in nano/vim)
echo "HISTTIMEFORMAT='%F %T '" >> ~/.bashrc
# HISTCONTROL=ignoreboth = ignorespace (lines starting with a space) + ignoredups (repeats)
source ~/.bashrc
history 5
```

## Quiz

```bash
cd ~/answers/e00
echo ctrl+a > q1    # start of line
echo ctrl+k > q2    # kill to end of line
echo ctrl+w > q3    # kill previous word
echo ctrl+y > q4    # yank (paste)
echo ctrl+r > q5    # reverse history search
echo '!$'   > q6    # last argument (Alt+. also accepted)
echo ctrl+z > q7    # suspend
echo ctrl+d > q8    # EOF
echo '!!'   > q9    # the previous command
```

Note the single quotes around `!$`. In double quotes, or with no quotes,
bash would expand it.
