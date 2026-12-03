#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"
H=/home/student

[[ -f $H/.ssh/id_ed25519 && -f $H/.ssh/id_ed25519.pub ]] && pass "1 an ed25519 SSH key in ~/.ssh" || fail "1 an ed25519 SSH key in ~/.ssh"
[[ $(sgit config --global gpg.format) == ssh ]] && pass "2 gpg.format = ssh (global)" || fail "2 gpg.format = ssh (global)"
[[ -n $(sgit config --global user.signingkey) ]] && pass "2 user.signingkey is set" || fail "2 user.signingkey is set"
[[ $(sgit config --global --type=bool commit.gpgsign) == true ]] && pass "2 commits are signed by default" || fail "2 commits are signed by default"
asf=$(sgit config --global gpg.ssh.allowedSignersFile)
asf=${asf/#\~/$H}
if [[ -n $asf && -f $asf ]] && grep -qF "$(cut -d' ' -f2 "$H/.ssh/id_ed25519.pub" 2>/dev/null)" "$asf"; then
    pass "3 your key is in the allowed signers file"
else
    fail "3 your key is in the allowed signers file (gpg.ssh.allowedSignersFile)"
fi

R=$P/signed
check_git "$R" "Signed commit" "4 signed/: the last commit is 'Signed commit'" log -1 --format=%s
sgit -C "$R" verify-commit HEAD && pass "4 ... and git verify-commit accepts it" || fail "4 ... and git verify-commit accepts it"
sgit -C "$R" verify-tag v1.0 && pass "5 v1.0 is a signed tag that verifies" || fail "5 v1.0 is a signed tag that verifies"
check_cmd q6 'Good "git" signature' "6 git log --show-signature for the last commit"
check_output q7 "$(sgit -C "$R" log --format='%G? %s' | awk '$1 == "N" {sub(/^N /, ""); print}')" "7 the subjects of the unsigned commits"

R=$P/gpg
[[ $(sgit -C "$R" config --local gpg.format) == openpgp ]] && pass "8 gpg/: uses OpenPGP (local setting)" || fail "8 gpg/: uses OpenPGP (local setting)"
check_git "$R" "Signed with GPG" "8 the last commit is 'Signed with GPG'" log -1 --format=%s
if sgit -C "$R" verify-commit HEAD && [[ $(sgit -C "$R" log -1 --format=%G?) == G ]]; then
    pass "8 ... with a good GPG signature"
else
    fail "8 ... with a good GPG signature"
fi
check_output q9 G "9 the %G? letter for a good signature"

finish
