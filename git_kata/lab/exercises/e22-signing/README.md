# Signed commits: proving who made a commit

**Scenario:** anyone can set `user.name` to your name (e00), so the
author line proves nothing. A **signature** made with your private key
does. Set up signing with an SSH key (the simple way) and with GPG (the
classic way), and verify signatures.

Practice repositories: `~/practice/e22/{signed,gpg}/`
Answers: `~/answers/e22/qN`

In this lab, create keys **without** a passphrase (press Enter). On a
real machine, always use one.

---

## Tasks

**SSH signing**

1. Create an ed25519 SSH key at the default place, `~/.ssh/id_ed25519`.
2. Configure git (globally) to sign with that key: SSH format, the key
   to use, and sign **every** commit by default.
3. Git needs a list of trusted keys to **verify** SSH signatures. Create
   an allowed signers file `~/.ssh/allowed_signers` with your email and
   public key, and tell git (globally) to use it.
4. In `signed/`, make a commit (change anything) called `Signed commit`.
   `git verify-commit HEAD` must accept it.
5. Create a **signed** annotated tag `v1.0` on it, message `Version 1.0`.
6. Save the output of `git log --show-signature -1` in `q6`.
7. Save the subjects of the commits in `signed/` that have **no**
   signature (newest first) in `q7`.

**GPG signing**

8. Create a GPG key for your name and email. In `gpg/` only (local
   config), switch the signature format to OpenPGP and use that key.
   Make a commit `Signed with GPG`; it must verify.
9. In `git log --format=%G?`, which letter means "good signature"?

Check your work with `kata check e22`.
