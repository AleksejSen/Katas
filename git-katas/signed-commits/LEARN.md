# Learn: Then find the ID part in output, i.e. the HEX string after "sec   rsa4096/" (see guide)

The ideas and commands behind this kata. The task itself is in [README.md](README.md); the general Git guide is [../LEARN.md](../LEARN.md).

## Concepts

- **Author is not proof**: `user.name` and `user.email` can be set to anything, so anyone can create commits that *look* like yours. A signature proves the commit was created by someone holding your private key.
- **Public/private keys**: You sign with your private key (protected by a passphrase). Anyone with your public key, e.g. GitHub, can verify. That is why only the public key is uploaded.
- **What is signed**: The signature covers the whole commit object, including the tree hash and parent hashes. Changing anything (amend, rebase, cherry-pick) creates a new commit that must be signed again, which happens automatically with `commit.gpgsign true`.
- **Verified badge**: GitHub/GitLab show "Verified" when the signature is valid **and** the key's email matches a verified email on your account and the commit's committer email.
- **SSH signing**: Since Git 2.34 you can also sign with an SSH key instead of GPG (`gpg.format ssh`), which many people find easier to set up.

## Commands

### `gpg --full-generate-key`

Creates a new GPG key pair (private key stays in your keyring, the public key can be shared).

### `gpg --list-secret-keys`

Lists your private keys. The long key ID is the hex string after `rsa4096/` (or `ed25519/`) on the `sec` line.

```bash
gpg --list-secret-keys --keyid-format=long
```

### `gpg --armor --export`

Prints the **public** key as text (`-----BEGIN PGP PUBLIC KEY BLOCK-----`) to paste into GitHub/GitLab. Copy it with `| clip` (Windows), `| pbcopy` (macOS) or `| xclip -selection clipboard` (Linux).

```bash
gpg --armor --export <KEY_ID>
```

### `git config user.signingkey`

Tells Git which key to sign with.

```bash
git config --global user.signingkey <KEY_ID>
```

### `git config commit.gpgsign`

Signs every commit automatically. `tag.gpgSign true` does the same for annotated tags.

```bash
git config --global commit.gpgsign true
```

### `git config gpg.program`

Chooses which `gpg` executable Git calls (needed when Git's bundled gpg cannot see your keys).

```bash
git config --global gpg.program "C:/Program Files (x86)/GnuPG/bin/gpg.exe"
```

### `git commit -S`

Creates a commit and adds a signature over the commit object (tree, parents, author, message). `--no-gpg-sign` skips signing once.

```bash
git commit -S -m "Signed commit"
```

### `git tag -s`

Creates a signed annotated tag.

```bash
git tag -s v1.0 -m "Release 1.0"
```

### `git log --show-signature`

Shows commits and asks gpg to check each signature (`Good signature from ...`).

```bash
git log -1 --show-signature
```

### `git log --format`

Compact signature overview. `%G?` prints `G` (good), `B` (bad), `U` (good, untrusted key), `N` (no signature) among others; `%GS` is the signer.

```bash
git log --format="%h %G? %GS %s"
```

### `git verify-commit` / `git verify-tag`

Verify one commit or tag; exit code is non-zero if the signature is missing or bad, so it can be used in scripts/CI.

```bash
git verify-commit HEAD
git verify-tag v1.0
```

### `git config alias.<name>`

Creates a shortcut so `git v` runs the given command. Quote the value when it contains spaces.

```bash
git config --global alias.v "log -1 --show-signature"
```

## Real-world use

- Many organisations require signed commits on protected branches (GitHub "Require signed commits"), and release tags are commonly signed so users can verify them.
- Keep your private key and passphrase safe, set an expiry date, and keep a revocation certificate. Never upload or commit the private key.
- Rebasing or amending re-creates commits; with `commit.gpgsign true` they are re-signed with **your** key. If you rewrite someone else's pushed history, coordinate first and push with `--force-with-lease`.
