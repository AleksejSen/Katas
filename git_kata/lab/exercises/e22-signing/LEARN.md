# Learn: signed commits

The author line of a commit is just text from your config; anyone can
write your name there. A **signature** is made with a private key that
only you have, and anyone with the matching public key can check it.
Hosting sites show such commits as **Verified**.

Git can sign with an **SSH key** (since git 2.34, the easy way: you
probably have one already) or with **GPG** (the classic way).

---

## 1. Keys in two sentences

You have a key **pair**: the private key stays on your machine (in
`~/.ssh/` or in GPG's keyring), the public key can be given to anyone.
What the private key signs, the public key can verify, and nothing else
can produce a valid signature.

A passphrase protects the private key on disk. Use one on real
machines; an agent (`ssh-agent`, `gpg-agent`) remembers it for a while
so you don't type it for every commit.

## 2. Signing with SSH

```bash
ssh-keygen -t ed25519 -C "you@example.com"          # creates ~/.ssh/id_ed25519 (+ .pub)
git config --global gpg.format ssh                   # the format is called gpg.*, even for SSH
git config --global user.signingkey ~/.ssh/id_ed25519.pub
git config --global commit.gpgsign true              # sign every commit
git config --global tag.gpgsign true                 # and every annotated tag
```

Without `commit.gpgsign`, sign single commits with `git commit -S`.

**Verifying** SSH signatures needs a list of keys you trust, the
*allowed signers* file: one line per key, the email (principal) first.

```bash
echo "you@example.com $(cat ~/.ssh/id_ed25519.pub)" >> ~/.ssh/allowed_signers
git config --global gpg.ssh.allowedSignersFile ~/.ssh/allowed_signers
```

The email must match the **committer** email of the commit. A team can
commit an allowed signers file with everybody's keys to the repository.

## 3. Signing with GPG

```bash
gpg --quick-gen-key "Ada Lovelace <ada@example.com>" default default never
gpg --list-secret-keys --keyid-format=long
```

```
sec   ed25519/67655B5DC75B8851 2026-12-03 [SC]
      753B3439DB90164B709A0B4767655B5DC75B8851
uid                 [ultimate] Kata Student <student@git-lab>
```

The key ID is after the `/` (or use the full fingerprint below it).

```bash
git config --global gpg.format openpgp       # the default
git config --global user.signingkey 67655B5DC75B8851
git config --global commit.gpgsign true
gpg --armor --export 67655B5DC75B8851        # the public key, to paste into GitHub/GitLab
```

GPG keeps its own trust database; your own keys are trusted
"ultimately", others' keys you import (`gpg --import`) and sign or
trust.

Settings can be per repository (without `--global`), for example a
work key in work repositories.

## 4. Checking signatures

```
$ git log --show-signature -1
commit 5f1abb5a31cd45cf6cddddbddc7ec4a1796f7ad0
Good "git" signature for student@git-lab with ED25519 key SHA256:OXw0FCR3reKuHsqGbPtG4IxUobzUCBEDXpGlX3npqrM
Author: Kata Student <student@git-lab>

    Signed commit
```

For a GPG signature git shows gpg's own output:

```
gpg: Signature made Thu Dec  3 10:03:32 2026 UTC
gpg:                using EDDSA key 753B3439DB90164B709A0B4767655B5DC75B8851
gpg: Good signature from "Kata Student <student@git-lab>" [ultimate]
```

```bash
git verify-commit HEAD           # exit status 0 = good
git verify-tag v1.0
git log --format='%h %G? %GS %s'
git merge --verify-signatures feature   # refuse to merge unsigned/bad commits
```

```
5f1abb5 G student@git-lab Signed commit
b782bd5 N  Add notes
cd6924a N  Initial commit
```

| `%G?` | Means |
|-------|-------|
| `G` | good signature |
| `B` | bad signature (the commit was changed) |
| `U` | good signature, but the key is not trusted |
| `X` / `Y` | good, but the signature / key has expired |
| `R` | good, but the key was revoked |
| `E` | can't check (key missing) |
| `N` | no signature |

`%GS` is the signer, `%GK` the key.

## 5. Signed tags

```bash
git tag -s v1.0 -m "Version 1.0"     # signed annotated tag
git verify-tag v1.0
```

Signing release tags is common even in projects that don't sign every
commit: it proves the release was made by a maintainer.

## 6. What a signature covers

The signature is over the whole commit object (e18): tree, parents,
author, committer, message. Change anything (amend, rebase,
cherry-pick) and it is a new commit that must be signed again; with
`commit.gpgsign true` git does that automatically.

For a **Verified** badge on GitHub/GitLab: upload the public key (as a
*signing* key for SSH), and the commit's email must be a verified email
of your account.

---

## Cheat sheet

| Task | Command |
|------|---------|
| SSH key | `ssh-keygen -t ed25519 -C EMAIL` |
| sign with SSH | `gpg.format ssh`, `user.signingkey ~/.ssh/id_ed25519.pub` |
| verify SSH | `gpg.ssh.allowedSignersFile` with `EMAIL KEY` lines |
| GPG key | `gpg --quick-gen-key "Name <email>"` |
| GPG key ID | `gpg --list-secret-keys --keyid-format=long` |
| sign with GPG | `gpg.format openpgp`, `user.signingkey KEYID` |
| sign always | `commit.gpgsign true`, `tag.gpgsign true` |
| sign once | `git commit -S`, `git tag -s` |
| check | `git verify-commit X`, `git verify-tag T`, `git log --show-signature` |
| overview | `git log --format='%h %G? %GS %s'` |
