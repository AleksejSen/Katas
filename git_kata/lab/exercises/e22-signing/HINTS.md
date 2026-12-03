# Hints: signed commits

1. `ssh-keygen -t ed25519 -C "your@email"`, Enter for the default file
   and twice for an empty passphrase. (`-N "" -f ~/.ssh/id_ed25519` does
   it without questions.)
2. `git config --global gpg.format ssh`,
   `git config --global user.signingkey ~/.ssh/id_ed25519.pub`,
   `git config --global commit.gpgsign true`.
3. One line: `EMAIL KEY`, e.g.
   `echo "$(git config user.email) $(cat ~/.ssh/id_ed25519.pub)" > ~/.ssh/allowed_signers`,
   then `git config --global gpg.ssh.allowedSignersFile ~/.ssh/allowed_signers`.
   The email must be the **committer** email of the commits.
4. A normal `git commit` now signs. `git verify-commit HEAD`.
5. `git tag -s v1.0 -m "Version 1.0"`, check with `git verify-tag v1.0`.
6. `git log --show-signature -1 > ~/answers/e22/q6`
7. `git log --format='%G? %s'`: `N` means no signature.
8. `gpg --quick-gen-key "Your Name <your@email>" default default never`
   (empty passphrase). `gpg --list-secret-keys --keyid-format=long`
   shows the key ID. In `gpg/`: `git config gpg.format openpgp` and
   `git config user.signingkey KEYID`.
9. Run `git log --format='%G? %s'` in `gpg/`.
