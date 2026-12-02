# Hints: terminal shortcuts

**B1 (typos):** `cat ~/practice/e00/fixme.txt`, select the line with the
mouse and paste it at the prompt. `Ctrl+A`, then `Alt+F` word by word.
`Ctrl+T` swaps two letters. Look at each word: command name, words in the
quotes, the path. The result must contain exactly `shortcuts are fast`.

**B2 (history):** your running shell loaded `~/.bash_history` when it
started, before the exercise added the line. Run `history -r` (or start a
new `bash`), then `Ctrl+R` and type `vault`. Or simply
`grep vault ~/.bash_history`.

**B3 (background):** `sleep 4242 &` is enough. Check with `jobs` and
`pgrep -a sleep`.

**B4:** section 4 of `kata learn e0`. Add two lines to `~/.bashrc`;
the checker opens a new shell, so test with `bash -ic 'echo $HISTCONTROL'`.

**Quiz:** everything is in sections 1 to 6 of `kata learn e0`.
Format: `ctrl+x`, `alt+x` or the literal history syntax (`!$`).
