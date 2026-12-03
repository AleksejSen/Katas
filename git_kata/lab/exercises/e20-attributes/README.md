# Attributes: line endings, binary files, diff and merge drivers

**Scenario:** the project is worked on from Windows and Linux, has
binary and compressed files, a changelog that conflicts on every merge,
and a local config file that each branch sets differently. A
`.gitattributes` file tells git how to treat each kind of file.

Practice repository: `~/practice/e20/proj/` (you are on `main`)
Answers: `~/answers/e20/qN`

---

## Tasks

**Line endings and binary files**

1. Create a committed `.gitattributes` in which all text files are
   normalised (`text=auto`), `*.sh` files are always checked out with
   LF line endings and `*.bat` files with CRLF.
2. `script.sh` was committed from Windows with CRLF. Make git store it
   (and any other text file) normalised, in a commit called
   `Normalize line endings`.
3. Mark `*.png` files as binary.

**Diffs and archives**

4. `data.txt.gz` is compressed text, so its diffs only say "Binary
   files differ". Set up a diff driver
   called `gzip` for `*.gz` that shows the uncompressed text. Then save
   the output of `git show COMMIT -- data.txt.gz` for the commit
   `Add a line to the data` (now readable) in `q4`.
5. Release archives must not contain the `tests/` folder. Make
   `git archive` leave it out.

**Merge drivers**

6. Every branch adds a line at the top of `CHANGELOG.md`, so merges
   always conflict there. Make git merge it by keeping **both** sides'
   lines (a built-in driver does that).
7. `config/local.ini` is different on every branch, and a merge must
   always keep the version of the branch you are on. Define a custom
   merge driver `keepmine` whose command is `true`, and use it for that
   file.
8. Commit your attributes, then merge `feature` into `main`. There must
   be no conflict, `CHANGELOG.md` gets both new lines, and
   `config/local.ini` stays as on `main`.
9. Which git command shows the attributes that apply to a file? Save an
   example command in `q9`.

Check your work with `kata check e20`.
