# Git Kata: Introduction to LFS

In this exercise we will be working with Git LFS.

Git LFS is not a core feature of Git but is a commonly used extension, and more or less adapted as the standard way of handling large (binary) files in Git.

In order to run this exercise, we need to have `git lfs` installed.

## Getting ready

### Install LFS

Mac:

```shell
brew install git-lfs
# or
port install git-lfs
```

Linux (distroes with apt):

```shell
sudo apt install git-lfs
```

Windows:
> Go to <https://git-lfs.github.com/>, download git-lfs installer and then install it.

Windows (chocolatey):

```shell
choco install git-lfs.install
```

or visit: <https://docs.github.com/en/repositories/working-with-files/managing-large-files/installing-git-large-file-storage>

### Activate LFS

Before you begin using LFS on your machine, you need to activate it once.

```shell
git lfs install
```

## Setup

1. Run `source setup.sh` (or `.\setup.ps1` in PowerShell)

When you have run the script, you should have two folders:

```txt
.
├── exercise
└── remote
```

and you should currently be in the `exercise` folder. `exercise` is a clone of `remote` and you will be pushing changes back to this remote in the exercise.

## The task

### Phase 1

1. Investigate the current state of the repository.
2. Notice that there is a 'large' file called file2.mpeg. We want to commit this file to our history, but we want to use LFS to handle this type of files for the efficiency it provides. We will have to tell this Git repository that it should handle *.mpeg files via LFS. You can use the `git lfs track ...` command for this. (Note: If you want a wild-card pattern for this, you will have to quote it like `'*.mpeg'` to avoid shell expansion)
3. As this repo didn't yet have a `.gitattributes` file, the `track` sub-command created one for us. Have a look at its content. This is a file we want to share, so add and commit it to the repo with a suitable commit message.
4. Now we are ready to actually add the big mpeg file to our repository but have it stored within the LFS "system". Due to the magic of LFS, this is 100% transparent. So just add the file like you would any other. Use `git lfs status` before and after to get a feel for what is happening. Now make a commit with the new file. Notice how this behaves exactly as with any other file. Even a `git push` behaves exactly as expected.
5. The only thing that has changed, is the way Git stores the actual file. Instead of storing the raw content directly, it has stored a reference to an object in the LFS-cache. If we want to inspect this, we can use the plumbing command `git cat-file` with a little trick:

   ```shell
   git cat-file -p HEAD:file2.mpeg
   ```

   (show the blob object of `file2.mpeg` as found at the commit referenced by `HEAD`.)

    Instead of printing the actual content of the file, it should now print something like:

    ```apacheconf
    version https://git-lfs.github.com/spec/v1
    oid sha256:30e14955ebf1352266dc2ff8067e68104607e750abb9d3b36582b8af909fcb58
    size 1048576
    ```

    This shows us that the content of the file is stored under an object id `30e14...` in the LFS cache, and that this content has a size of over 2Mb. The size of this local "reference" to the mpeg file is only 132 bytes! (as can be witnessed by `git cat-file -s HEAD:file2.mpeg`)
6. Let's try to modify one of these files.
Luckily they are not actually really mpeg files so we can just "cheat" and use our good old trick to add more content:

    ```shell
    echo "more" >> file2.mpeg
    ```

7. Use `git lfs status` and see how it reflects the change in the file. How does this differ from what a normal `git status` displays? Add the file and run the command again. Commit and check again.
8. Now push the waiting changes to the remote.

### Phase 2

Let us now pretend to be a second developer.

1. Leave the exercise folder and go back up to the `lfs` exercise folder with `cd ..`.
2. Now let us make a new clone of the (local) remote. We can force Git to behave more like a regular clone by using:

   ```shell
   git clone --no-local remote newclone
   ```

3. cd into the `newclone` folder and investigate a bit. Notice how everything has just worked out by magic, and all checkout files have the expected size and content?
4. Feel free to make more changes in any of the two remotes and push/pull these as time allows.

### Bonus round

1. Let's have a look at what happened on the remote (i.e. the `remote` folder). Note that this is a "bare" repo, so it will look quite different than a normal Git repo folder (e.g. there is no workspace with files, so we only have the "internals" that are normally stored in `.git`.) Go to the `git-katas/lfs/remote` folder.
2. Notice that this folder, apart from usual `git/` content also now has a `lfs` subfolder. Under this folder we find the actual file contents of the large files that were "translated" and pushed by the LFS extension.

## Useful commands

- Initialize Git LFS:

    ```lfs
    git lfs install
    ```

- Track files that match a glob:

    ```shell
    git lfs track <file-pattern>
    git lfs track '*.bin'
    ```

- List already tracked patterns:

    ```shell
    git lfs track
    ```

- List tracked files that have been committed:

    ```shell
    git lfs ls-files
    ```

- Show status regarding LFS files

    ```shell
    git lfs status
    ```

## Additional information

## Commands explained

| Command | Variants used here | What it does |
| --- | --- | --- |
| `git lfs install` | `git lfs install` (once per user), `git lfs install --local` | Registers the LFS *clean/smudge filter* in your Git config and installs LFS hooks (e.g. `pre-push`) in the current repository. Without it, Git does not know how to turn pointer files into real content. |
| `git lfs track` | `git lfs track '*.mpeg'`, `git lfs track` (no args) | Adds a pattern to `.gitattributes` (e.g. `*.mpeg filter=lfs diff=lfs merge=lfs -text`). It does not stage or commit anything by itself; it only changes how *future* `git add` of matching files behaves. Without arguments it lists tracked patterns. |
| `git lfs untrack` | `git lfs untrack '*.mpeg'` | Removes a pattern from `.gitattributes`. Files already committed stay in LFS. |
| `git lfs status` | `git lfs status` | Like `git status`, but shows for each LFS-relevant file whether it will be stored as an LFS object or as a normal Git blob, and which LFS objects are waiting to be pushed. |
| `git lfs ls-files` | `git lfs ls-files`, `git lfs ls-files -s` | Lists files in the current commit that are stored in LFS (`-s` adds sizes). |
| `git status` / `git add` / `git commit` / `git push` | `git add file2.mpeg` | Normal commands. With LFS active, `git add` runs the *clean* filter: the big file goes into `.git/lfs/objects` and only a small pointer is put in the staging area. `git push` uploads the LFS objects (via the pre-push hook) before pushing the commits. |
| `git cat-file` | `git cat-file -p HEAD:file2.mpeg`, `git cat-file -s HEAD:file2.mpeg` | Plumbing command that prints a Git object. `-p` pretty-prints its content and `-s` prints its size. `HEAD:path` means "the blob at `path` in the commit `HEAD`", so you see what Git *really* stored: the pointer, not the video. |
| `git log` | `git log --oneline --stat` | Shows history. `--stat` shows that the commit touched `file2.mpeg`, even though only a pointer was stored. |
| `git clone --no-local` | `git clone --no-local remote newclone` | When cloning a local path Git normally hard-links/copies the object folder directly. `--no-local` forces the normal transport, so the clone behaves like one from a server, including downloading LFS content on checkout (*smudge* filter). |
| `git lfs pull` / `git lfs fetch` | `git lfs pull` | Downloads LFS objects for the current checkout and replaces pointer files with real content. Useful if you cloned with `GIT_LFS_SKIP_SMUDGE=1` or LFS was not installed at clone time. |
| `git lfs migrate` | `git lfs migrate import --include='*.mp3'` | Rewrites **existing history** so that already committed files (like `file1.mp3` in this kata) are moved into LFS. This changes commit ids, so treat it like any history rewrite. |

## Concepts

- **Pointer files**: With LFS, the Git repository only stores a tiny text file (version, `oid sha256:...`, `size`) for each large file. The real bytes live in the LFS store (`.git/lfs/objects` locally, `lfs/` on the remote/server).
- **Clean and smudge filters**: `.gitattributes` tells Git to pass matching files through the `lfs` filter. *Clean* runs on `git add` (real file -> pointer) and *smudge* runs on checkout (pointer -> real file). That is why your working directory always shows the real file.
- **`.gitattributes` must be committed**: The tracking rules are shared through the repository. If a teammate does not have the `.gitattributes` change, their `git add` would store the file as a normal blob.
- **LFS only affects new additions**: `file1.mp3` was committed before tracking existed, so it is still a normal Git blob in history. Tracking a pattern never rewrites old commits (that is what `git lfs migrate` is for).
- **Why it matters**: Every clone downloads the full history. Large binary files that change often make the repository huge. With LFS, clones only download the large file versions they actually check out.

## Workflow walkthrough

<details>
<summary>Spoiler: step-by-step solution</summary>

Run `git lfs install` once before `source setup.sh`. You are now in `lfs/exercise`.

1. Look around:

   ```bash
   git log --oneline --stat
   git status
   ls -lh
   ```

   You should see three commits (`Initial commit`, `Some small files`, `Add actual mp3`) and an untracked `file2.mpeg` of about 1 MB.

2. Track `*.mpeg` with LFS and commit the rules:

   ```bash
   git lfs track '*.mpeg'
   cat .gitattributes          # *.mpeg filter=lfs diff=lfs merge=lfs -text
   git add .gitattributes
   git commit -m "Track mpeg files with LFS"
   ```

3. Add the big file like any other file:

   ```bash
   git lfs status
   git add file2.mpeg
   git lfs status              # file2.mpeg is now listed as an LFS object to be committed
   git commit -m "Add video"
   git lfs ls-files            # file2.mpeg is listed
   git push
   ```

   During `git push` you should see LFS upload the object before the normal push output.

4. Look at what Git actually stored:

   ```bash
   git cat-file -p HEAD:file2.mpeg   # a 3-line pointer, not the file content
   git cat-file -s HEAD:file2.mpeg   # around 130 bytes
   git cat-file -s HEAD:file1.mp3    # about 1 MB: this one is NOT in LFS
   ```

5. Change the file and follow it through the three stages:

   ```bash
   echo "more" >> file2.mpeg
   git status && git lfs status     # modified, not staged
   git add file2.mpeg
   git lfs status                   # staged as a new LFS object
   git commit -m "Update video"
   git lfs status                   # clean, but an object waits to be pushed
   git push
   ```

6. Be a second developer:

   ```bash
   cd ..
   git clone --no-local remote newclone
   cd newclone
   ls -lh                    # file2.mpeg has its full size and real content
   git lfs ls-files
   git cat-file -p HEAD:file2.mpeg   # still only a pointer inside Git
   ```

7. Bonus: look inside the bare remote:

   ```bash
   cd ../remote
   ls                        # normal bare repo folders plus an lfs/ folder
   find lfs -type f          # the stored LFS objects, named by their sha256
   ```

</details>

## Real-world use

- Use LFS for large binary assets that change over time (videos, images, audio, design files, game assets, datasets). Set up `git lfs track` **before** the first commit of such files, and commit `.gitattributes` early.
- Your Git host must support LFS (GitHub, GitLab, Bitbucket and Azure DevOps do) and it often has storage/bandwidth quotas.
- `git lfs migrate import` rewrites history. Only use it on unpushed history, or coordinate with the team and push with `git push --force-with-lease`.
