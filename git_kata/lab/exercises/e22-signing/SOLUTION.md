# Solution: signed commits

```bash
a=~/answers/e22
email=$(git config user.email)

# 1
mkdir -p ~/.ssh
[ -f ~/.ssh/id_ed25519 ] || ssh-keygen -q -t ed25519 -N "" -C "$email" -f ~/.ssh/id_ed25519

# 2
git config --global gpg.format ssh
git config --global user.signingkey ~/.ssh/id_ed25519.pub
git config --global commit.gpgsign true

# 3
echo "$email $(cat ~/.ssh/id_ed25519.pub)" > ~/.ssh/allowed_signers
git config --global gpg.ssh.allowedSignersFile ~/.ssh/allowed_signers

# 4-7
cd ~/practice/e22/signed
echo "signed" >> README.md
git commit -am "Signed commit"
git verify-commit HEAD
git tag -s v1.0 -m "Version 1.0"
git verify-tag v1.0
git log --show-signature -1 > $a/q6
git log --format='%G? %s'
git log --format='%G? %s' | awk '$1 == "N" {sub(/^N /, ""); print}' > $a/q7

# 8. a GPG key without passphrase (lab only!)
gpg --batch --passphrase '' --quick-gen-key "$(git config user.name) <$email>" default default never
keyid=$(gpg --list-secret-keys --with-colons "$email" | awk -F: '/^sec/ {print $5; exit}')
cd ~/practice/e22/gpg
git config gpg.format openpgp
git config user.signingkey "$keyid"
echo "signed" >> README.md
git commit -am "Signed with GPG"
git verify-commit HEAD
git log --format='%G? %s'

# 9
echo G > $a/q9
```
