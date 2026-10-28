### Signed Commits

This exercise walks you through the process of setting up GPG signing of commits, and how to verify them.
We will use Github as the remote repository, but the process is the same for Gitlab .
The format is a bit different than the other exercises, since it is more of a guide than a kata.
There are therefore no setup script.

## Setup:

On the workstation, you need to setup a tool that can produce GPG keys.

- Install a version of the GPG tool. For windows the best option is probably Gpg4win which can be 
installed from [GPG4win.org](https://gpg4win.org/download.html) or via Chocolatey (`choco install Gpg4win`)
- Basically just follow the [Github step by step guide](https://docs.github.com/en/authentication/managing-commit-signature-verification/generating-a-new-gpg-key): or [Gitlab help GPG guide](https://docs.gitlab.com/ee/user/project/repository/signed_commits/gpg.html) or follow the shorter/longer instructions below.


### Generate key


> :bulb: Note: Before generating a new GPG key, make sure you've verified your email address. If you haven't verified your email address, you won't be able to sign commits and tags with GPG. For more information, see "Verifying your email address." The email address used for your GPG key should match an email address in your git config. For more information, see [Setting your commit email address in Git](https://docs.github.com/en/account-and-profile/setting-up-and-managing-your-personal-account-on-github/managing-email-preferences/setting-your-commit-email-address#setting-your-commit-email-address-in-git)

- Open a terminal on your workstation.
- Enter `gpg --full-generate-key`.
- Select the default options when prompted for key type and key size.
- Set the expiration date you are comfortable with. If you don't want your key to expire, press Enter.

Note: When asked to enter your email address, ensure that you enter the verified email address for your GitHub account. To keep your email address private, use your GitHub-provided no-reply email address. For more information, see ["Verifying your email address."](https://docs.github.com/en/account-and-profile/setting-up-and-managing-your-personal-account-on-github/managing-email-preferences/verifying-your-email-address
)

- You will be asked for a Passphrase (remember to store this on a secured location in case you forgot it)

## Export key

This is well described in the Gitlab guide, but basically just run:

```bash
gpg --list-secret-keys --keyid-format LONG
# Then find the ID part in output, i.e. the HEX string after "sec   rsa4096/" (see guide)
gpg --armor --export <KEY_ID> 
# will print out the public key, which is what you need for Girhub.
# For convenience, just run:
gpg --armor --export <KEY_ID> | clip
# to send output directly to your clipboard (aka. copy/paste buffer)
```

## Add key to your Github account

- Go to your Github account settings and into the keys section https://github.com/settings/keys
- Click "New GPG key"
- Paste the key you copied from the previous step into the "Key" field.
- Click "Add GPG key"
- Confirm the action by entering your Github password/ 2FA code.

## Configure Git

Tell Git about your new key:

```bash
git config --global user.signingkey <KEY ID>
```

This will let you sign individual commits manually with `git commit -S`

If you want Git to automatically sign all your commit, which I suggest:

```bash
git config --global commit.gpgsign true
```

### Tell Git to use GPG4Win for signing

You may get the following error when running `git commit -S -m "<message>"`:

```
gpg: skipped "5D882E3762132C82": No secret key
gpg: signing failed: No secret key
error: gpg failed to sign the data
fatal: failed to write commit object
```

Git is by default using a bundled version of GPG. If you have installed GPG4win, your key will be
stored in a different location than the bundled GPG expects.
To remedy this, you have to tell Git which GPG to use.

In Powershell:

``` powershell
git config --global gpg.program $(Resolve-Path (Get-Command gpg | Select-Object -Expand Source) | Select-Object -Expand Path)
```

In Git Bash:

``` bash
git config --global gpg.program $(cygpath -w $(which --all gpg | grep "/c/"))  # Assumes that GPG4Win is installed on C:
```

## Caching Passphrase

In the default setup, every commit will query you for your passphrase for every commit, and since you have ofcourse used a very long safe passphrase, this quickly becomes very annoying.

It is possibly to set a "expiry" timeout for this, so it asks less frequently, and it seems there are at least two ways to do that.

### Method 1, using Kleopatra

If you have set up GPG using Gpg4win, it should also ahve installed a management utility called Kleopatra. (which you could probably also have used to create the key)

- Open Kleopatra
- Open Settings (ctrl + shit + ,)
- Go to "GnuPG System" -> "Private keys"
- In the field for "Set maximum PIN cache lifetime to N seconds" you can set your desired expiration, e.g. 7200 to cache for 2 hours.

### Method 2, using gpg-agent

E.g If you have used regular gpg instead of Gpg4Win.

Note: *Not tested. (If you do and it works, please remove this note)*

- Edit or create the file `%APPDATA%/gpg-agent.conf`
- Add the following (edit to your liking)

```conf
default-cache-ttl 72000
max-cache-ttl 72000
```

## Verifying commits

You can verify an existing commit with e.g.:

```bash
git log -1 --show-signature
```

![Example of git log with signature](git-log-show-signature.png)

I have added a git alias for this with:

```bash
git config --global alias.v log -1 --show-signature
```



### Further information

- Blog on secure supply chain: https://www.eficode.com/blog/mitigate-against-attacks-secure-your-software-delivery-chain
- An additional, informative, and entertaining view on these from Kelsey Hightower is available at: https://www.youtube.com/watch?v=VHcw4BUNsBc
## Commands explained

| Command | Variants | What it does |
| --- | --- | --- |
| `gpg --full-generate-key` | | Creates a new GPG key pair (private key stays in your keyring, the public key can be shared). |
| `gpg --list-secret-keys` | `gpg --list-secret-keys --keyid-format=long` | Lists your private keys. The long key ID is the hex string after `rsa4096/` (or `ed25519/`) on the `sec` line. |
| `gpg --armor --export` | `gpg --armor --export <KEY_ID>` | Prints the **public** key as text (`-----BEGIN PGP PUBLIC KEY BLOCK-----`) to paste into GitHub/GitLab. Copy it with `\| clip` (Windows), `\| pbcopy` (macOS) or `\| xclip -selection clipboard` (Linux). |
| `git config user.signingkey` | `git config --global user.signingkey <KEY_ID>` | Tells Git which key to sign with. |
| `git config commit.gpgsign` | `git config --global commit.gpgsign true` | Signs every commit automatically. `tag.gpgSign true` does the same for annotated tags. |
| `git config gpg.program` | `git config --global gpg.program "C:/Program Files (x86)/GnuPG/bin/gpg.exe"` | Chooses which `gpg` executable Git calls (needed when Git's bundled gpg cannot see your keys). |
| `git commit -S` | `git commit -S -m "Signed commit"` | Creates a commit and adds a signature over the commit object (tree, parents, author, message). `--no-gpg-sign` skips signing once. |
| `git tag -s` | `git tag -s v1.0 -m "Release 1.0"` | Creates a signed annotated tag. |
| `git log --show-signature` | `git log -1 --show-signature` | Shows commits and asks gpg to check each signature (`Good signature from ...`). |
| `git log --format` | `git log --format="%h %G? %GS %s"` | Compact signature overview. `%G?` prints `G` (good), `B` (bad), `U` (good, untrusted key), `N` (no signature) among others; `%GS` is the signer. |
| `git verify-commit` / `git verify-tag` | `git verify-commit HEAD`, `git verify-tag v1.0` | Verify one commit or tag; exit code is non-zero if the signature is missing or bad, so it can be used in scripts/CI. |
| `git config alias.<name>` | `git config --global alias.v "log -1 --show-signature"` | Creates a shortcut so `git v` runs the given command. Quote the value when it contains spaces. |

## Concepts

- **Author is not proof**: `user.name` and `user.email` can be set to anything, so anyone can create commits that *look* like yours. A signature proves the commit was created by someone holding your private key.
- **Public/private keys**: You sign with your private key (protected by a passphrase). Anyone with your public key, e.g. GitHub, can verify. That is why only the public key is uploaded.
- **What is signed**: The signature covers the whole commit object, including the tree hash and parent hashes. Changing anything (amend, rebase, cherry-pick) creates a new commit that must be signed again, which happens automatically with `commit.gpgsign true`.
- **Verified badge**: GitHub/GitLab show "Verified" when the signature is valid **and** the key's email matches a verified email on your account and the commit's committer email.
- **SSH signing**: Since Git 2.34 you can also sign with an SSH key instead of GPG (`gpg.format ssh`), which many people find easier to set up.

## Workflow walkthrough

<details>
<summary>Spoiler: step-by-step solution</summary>

There is no setup script. Try it in a throw-away repository.

1. Create and find your key:

   ```bash
   gpg --full-generate-key                    # defaults are fine, use your Git email
   gpg --list-secret-keys --keyid-format=long
   # sec   rsa3072/3AA5C34371567BD2 ...  ->  KEY_ID=3AA5C34371567BD2
   ```

2. Upload the public key to GitHub (Settings -> SSH and GPG keys -> New GPG key):

   ```bash
   gpg --armor --export 3AA5C34371567BD2
   ```

3. Configure Git:

   ```bash
   git config --global user.signingkey 3AA5C34371567BD2
   git config --global commit.gpgsign true
   git config --global user.email          # must match the email in the key
   ```

   On Linux/macOS, if signing fails with `Inappropriate ioctl for device`, add `export GPG_TTY=$(tty)` to your shell profile.

4. Make a signed commit and a signed tag:

   ```bash
   mkdir /tmp/signing-test && cd /tmp/signing-test
   git init
   echo "hello" > hello.txt
   git add hello.txt
   git commit -m "My first signed commit"     # gpg asks for your passphrase
   git tag -s v0.1 -m "Signed tag"
   ```

5. Verify:

   ```bash
   git log -1 --show-signature                # gpg: Good signature from "Your Name <you@example.com>"
   git verify-commit HEAD && echo OK
   git verify-tag v0.1
   git log --format="%h %G? %s"               # G = good signature
   ```

6. See an unsigned commit for comparison:

   ```bash
   git commit --allow-empty --no-gpg-sign -m "Unsigned"
   git log --format="%h %G? %s"               # N for the new commit
   git verify-commit HEAD                     # fails, non-zero exit code
   ```

7. Optional, SSH signing instead of GPG:

   ```bash
   git config --global gpg.format ssh
   git config --global user.signingkey ~/.ssh/id_ed25519.pub
   ```

   Upload the same public key on GitHub as a **Signing key**. Local verification needs an allowed signers file (`gpg.ssh.allowedSignersFile`).

8. Push the commit to a GitHub repository and look for the "Verified" badge in the commit list.

</details>

## Real-world use

- Many organisations require signed commits on protected branches (GitHub "Require signed commits"), and release tags are commonly signed so users can verify them.
- Keep your private key and passphrase safe, set an expiry date, and keep a revocation certificate. Never upload or commit the private key.
- Rebasing or amending re-creates commits; with `commit.gpgsign true` they are re-signed with **your** key. If you rewrite someone else's pushed history, coordinate first and push with `--force-with-lease`.
