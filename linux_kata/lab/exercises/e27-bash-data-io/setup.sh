#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

fresh_dirs
cd $P
for s in topusers table mkconf url count lib app diffdirs safe-count runlog parallel menu tree tally pathinfo svc; do
    printf '#!/usr/bin/env bash\n' > $s.sh
    chmod 755 $s.sh
done
printf '#!/usr/bin/expect -f\n' > unlock.exp
chmod 755 unlock.exp

# 1 topusers.sh: TIMESTAMP USER ACTION
{
    i=0
    for e in alice:failed bob:ok carol:failed alice:failed bob:failed eve:ok carol:failed \
             alice:failed dave:failed carol:failed bob:failed alice:ok carol:failed alice:failed \
             eve:ok bob:failed carol:failed alice:failed; do
        printf '2026-11-30T10:%02d:%02d %s %s\n' $((i / 60)) $((i % 60)) "${e%%:*}" "${e#*:}"
        i=$((i + 7))
        (( i == 42 )) && echo
    done
} > auth.log

# 2 table.sh (last line without a newline on purpose)
printf 'host,cpus,mem_mb,role\nweb01,4,8192,web\nweb02,4,8192,web\n\ndb01,16,65536,db\ncache01,2,4096,cache' > hosts.csv

# 5 count.sh
mkdir -p logs-tree/{2026/{11,12},.cache,old}
touch logs-tree/{app,error}.log logs-tree/notes.txt logs-tree/config.yml logs-tree/.hidden.log \
      logs-tree/.cache/x.log logs-tree/2026/11/{a,b}.log logs-tree/2026/12/c.log logs-tree/2026/readme.md

# 6 app.sh + lib.sh
cat > child.sh <<'SH'
#!/usr/bin/env bash
# child.sh - shows which variables it inherited from its parent
echo "APP_ENV=${APP_ENV-unset} DB_PASS=${DB_PASS-unset} LEVEL=${LEVEL-unset}"
SH
chmod 755 child.sh

# 7 diffdirs.sh
mkdir -p release-1.0 release-1.1
touch release-1.0/{app.py,config.yml,legacy.py,README.md,.env}
touch release-1.1/{app.py,config.yml,README.md,.env,requirements.txt,"new feature.md"}

# 10 parallel.sh: a slow health probe
cat > probe.sh <<'SH'
#!/usr/bin/env bash
# probe.sh HOST - takes 1 second; fails for hosts whose name contains "down"
sleep 1
[[ $1 != *down* ]]
SH
chmod 755 probe.sh

# 12 tree.sh
mkdir -p site/{css,js/vendor,.git}
touch site/index.html site/readme.txt site/css/style.css site/js/app.js site/js/vendor/lib.js site/.git/HEAD
ln -s js site/current

# 13 unlock.exp: an interactive program that insists on a keyboard
cat > vault.sh <<'SH'
#!/usr/bin/env bash
# vault.sh - interactive login. The first time it also asks you to accept the terms.
cd "$(dirname "$0")" || exit 2
read -r -p "Username: " user
read -r -s -p "Password: " pass; echo
if [[ $user != deploy || $pass != hunter2 ]]; then
    echo "Access denied"
    exit 1
fi
if [[ ! -e .vault-seen ]]; then
    read -r -p "Accept the terms of use? [y/n] " a
    [[ $a == y ]] || { echo "You must accept the terms"; exit 1; }
    touch .vault-seen
fi
sleep 1
echo "TOKEN=vlt-8f3a2c"
SH
chmod 755 vault.sh
give_to_student
