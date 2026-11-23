# Git Kata: Git objects
Objects are stored in `<repository>/.git/objects` in subfolders matching the first two chars of the sha.
`fc1da6e8f` is therefore the file: `.git/objects/fc/1da6e8f`.

`git cat-file` inflates and shows the content of what ever _ref_ you pass it.
`-p` asks `cat-file` to pretty-print the content of an object.

`git ls-tree master .` inflates and lists the content of a folder.

## Task
1. Use `git log` to find the sha of a commit
2. Locate the file in the `.git` folder
3. What is in the file?
4. Use `git cat-file -p <sha>` to inflate and view the content.
5. Use `git cat-file` to look at the tree referenced in your commit
6. Use `git cat-file` to look at the parent commit
7. Do these commands work in the `.git` folder? Do you have to be in there?
8. Compare `cat-file` looking at a _tree_ object to using `ls-tree` on a _commit_
9. How does it look on an older commit compared to what you have in `HEAD`?

## Learn

The concepts and commands behind this kata are explained in [LEARN.md](LEARN.md).

## Workflow walkthrough

<details>
<summary>Spoiler: step-by-step solution</summary>

This kata has no setup script. Use a small repository with loose objects, for example the `exercise` folder from another kata (e.g. run `source setup.sh` in `rebase-exec` or `bisect`), or create one:

```bash
mkdir /tmp/objects-kata && cd /tmp/objects-kata && git init
echo "hello" > file.txt && git add file.txt && git commit -m "first"
mkdir src && echo "code" > src/main.txt && git add src && git commit -m "second"
```

1. Find the sha of a commit.

    ```bash
    git log --oneline
    git rev-parse HEAD          # full 40-char sha
    ```

2. Locate the file in the `.git` folder. Take the first two characters as the folder name and the rest as the file name.

    ```bash
    sha=$(git rev-parse HEAD)
    ls -l .git/objects/${sha:0:2}/${sha:2}
    ```

3. What is in the file?

    ```bash
    cat .git/objects/${sha:0:2}/${sha:2}      # binary garbage: it is zlib-compressed
    python3 -c "import sys,zlib; print(zlib.decompress(open(sys.argv[1],'rb').read()))" .git/objects/${sha:0:2}/${sha:2}
    ```

    Decompressed, you see something like `b'commit 202\x00tree <sha>\nparent <sha>\nauthor ...'`: the type, the size, a null byte and the content.

4. Let git inflate and pretty-print it.

    ```bash
    git cat-file -t HEAD     # commit
    git cat-file -p HEAD
    ```

    You see the `tree` line, a `parent` line (not for the very first commit), `author`, `committer`, an empty line and the message.

5. Look at the tree of your commit.

    ```bash
    git cat-file -p HEAD^{tree}    # or copy the sha from the "tree" line
    ```

    Each line is `<mode> <type> <sha>\t<name>`, e.g. `100644 blob ... file.txt` and `040000 tree ... src`. Go deeper by running `git cat-file -p` on a blob sha (shows file content) or a tree sha (shows the sub-folder).

6. Look at the parent commit.

    ```bash
    git cat-file -p HEAD^      # or: git cat-file -p <sha from the parent line>
    ```

7. Do these commands work inside `.git`?

    ```bash
    cd .git && git cat-file -p HEAD && cd ..
    ```

    Yes. Git finds the repository from any folder inside the working tree or inside `.git`. You do not have to be inside `.git`; anywhere in the repository works.

8. Compare `cat-file` on a tree with `ls-tree` on a commit.

    ```bash
    git cat-file -p HEAD^{tree}
    git ls-tree HEAD
    git ls-tree master .
    git ls-tree -r HEAD        # also lists files in sub-folders
    ```

    The output is the same: `ls-tree` accepts a commit and automatically uses its tree.

9. Compare an older commit with `HEAD`.

    ```bash
    git ls-tree HEAD~1
    git ls-tree HEAD
    ```

    Entries for unchanged files have the **same blob sha** in both commits: git reuses the object instead of storing the file again. Only changed or new files and folders get new shas.

</details>

