#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
H=/home/student/.ssh
as_student() { sudo -u student -H "$@"; }

[[ -f $H/id_ed25519 && -f $H/id_ed25519.pub ]] && pass "1 ed25519 key pair in ~/.ssh" || fail "1 ed25519 key pair in ~/.ssh/id_ed25519"
grep -q 'student@kata$' $H/id_ed25519.pub 2>/dev/null && pass "1 comment student@kata" || fail "1 comment student@kata"
[[ $(stat -c %a $H/id_ed25519 2>/dev/null) == 600 ]] && pass "1 private key is 600" || fail "1 private key is 600"

AK=/home/deploy/.ssh/authorized_keys
pub=$(awk '{print $2}' $H/id_ed25519.pub 2>/dev/null)
[[ -n $pub ]] && grep -qF "$pub" $AK 2>/dev/null && pass "2 key in deploy's authorized_keys" || fail "2 key in deploy's authorized_keys"
[[ $(stat -c %U:%a /home/deploy/.ssh 2>/dev/null) == deploy:700 && $(stat -c %U $AK 2>/dev/null) == deploy ]] \
    && pass "2 ~deploy/.ssh owned by deploy, 700" || fail "2 ~deploy/.ssh owned by deploy, 700"
check_cmd q3 '^192\.168\.88\.1 [0-9]+ 192\.168\.88\.2 22$'           "3 SSH_CONNECTION on app01"

cfg=$(as_student ssh -G app 2>/dev/null)
grep -qE '^hostname (app01|192\.168\.88\.2)$' <<< "$cfg" && pass "4 Host app → app01" || fail "4 Host app → app01 (~/.ssh/config)"
grep -qx 'user deploy' <<< "$cfg" && pass "4 User deploy" || fail "4 User deploy"
grep -qE '^identityfile (~|/home/student)/\.ssh/id_ed25519$' <<< "$cfg" && pass "4 IdentityFile id_ed25519" || fail "4 IdentityFile ~/.ssh/id_ed25519"
as_student ssh -o BatchMode=yes -o ConnectTimeout=5 app true &>/dev/null && pass "4 'ssh app' works without a password" || fail "4 'ssh app' works without a password"

check_output q5 "app01 dashboard: all systems nominal (token tun-5e7b)"  "5 dashboard through the tunnel"
[[ $(stat -c %U /home/deploy/notes.txt 2>/dev/null) == deploy ]] && cmp -s /home/deploy/notes.txt $P/notes.txt \
    && pass "6 notes.txt copied to deploy@app01" || fail "6 notes.txt copied to deploy@app01"

if [[ -d /home/deploy/site ]] && diff -r $P/site /home/deploy/site &>/dev/null; then
    pass "10 site/ mirrored to deploy@app01 (old.html deleted)"
else
    fail "10 site/ mirrored to deploy@app01 (same files, old.html deleted)"
fi
[[ $(stat -c %U /home/deploy/site/index.html 2>/dev/null) == deploy ]] && pass "10 files on app01 belong to deploy" || fail "10 files on app01 belong to deploy"
if [[ -f $H/recovered.pub ]] && [[ $(awk '{print $1, $2}' $H/recovered.pub) == "$(sudo -u student ssh-keygen -y -f $H/id_ed25519 2>/dev/null | awk '{print $1, $2}')" ]]; then
    pass "11 recovered.pub matches the private key"
else
    fail "11 ~/.ssh/recovered.pub matches the private key"
fi
eff=$(sshd -T 2>/dev/null)
sshd -t 2>/dev/null && pass "7 sshd config is valid (sshd -t)" || fail "7 sshd config is valid (sshd -t)"
ok test -f /etc/ssh/sshd_config.d/90-kata.conf                          -- "7 drop-in /etc/ssh/sshd_config.d/90-kata.conf"
for kv in 'permitrootlogin no' 'passwordauthentication no' 'maxauthtries 3'; do
    grep -qx "$kv" <<< "$eff" && pass "7 $kv" || fail "7 $kv"
done
[[ $(awk '$1 == "allowusers" {for (i = 2; i <= NF; i++) print $i}' <<< "$eff" | sort | tr '\n' ' ') == "deploy student " ]] \
    && pass "7 AllowUsers student deploy" || fail "7 AllowUsers student deploy"

check_output q8 "$(ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub | awk '{print $2}')" "8 fingerprint of app01's host key"
check_cmd q9 '^(eval +"?\$\(ssh-agent( +-s)?\)"? *(;|&&) *)?ssh-add( +~/\.ssh/id_ed25519)? *$|^ssh-add( |$)' "9 add your key to the agent"

finish
