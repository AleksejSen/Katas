# Hints: attributes

1. One pattern and its attributes per line, like `.gitignore`:
   `* text=auto`, `*.sh text eol=lf`, `*.bat text eol=crlf`. Then
   `git add .gitattributes`.
2. Attributes apply when files are added. `git add --renormalize .`
   re-adds every file with the new rules; then commit (together with
   `.gitattributes`).
3. `*.png binary` (= `-text -diff`, plus `-merge`).
4. In `.gitattributes`: `*.gz diff=gzip`. In the config (not committed):
   `git config diff.gzip.textconv "zcat"`. Find the commit with
   `git log --oneline`, then `git show HASH -- data.txt.gz > ~/answers/e20/q4`.
5. `tests/ export-ignore` (or `tests/** export-ignore`). `git archive`
   reads `.gitattributes` from the commit you archive, so commit it.
6. `CHANGELOG.md merge=union`
7. `config/local.ini merge=keepmine` and
   `git config merge.keepmine.driver true`. A merge driver gets the files
   as arguments and must leave the result in the "ours" file; `true` does
   nothing and succeeds, so ours stays.
8. `git merge feature`.
9. `git check-attr -a FILE`
