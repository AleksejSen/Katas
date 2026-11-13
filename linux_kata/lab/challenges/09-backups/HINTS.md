# Hints: backups

1. `tar -czf ARCHIVE -C /srv website` changes into `/srv` first, so paths
   start with `website/`. Add `--exclude='*.log' --exclude='website/cache'`
   **before** the directory argument. Check with `tar -tzf ARCHIVE | head`.
2. `tar -tzf FILE` lists members. Directories end with `/`, so
   `grep -v '/$' | wc -l` counts only files. `tar -tvzf` shows file types too.
3. `tar -xzf FILE -O MEMBER` (capital O) extracts to **stdout**. Member
   names include the top-level directory: `release-2.4.1/config/app.conf`.
4. `tar -xzf FILE -C /tmp/restore MEMBER`. Create the target dir first.
5. `rsync -a --delete SRC/ DEST/`. The trailing slash on SRC matters!
   Try `--dry-run` (`-n`) with `-v` first.
6. `gzip FILE` replaces the file with `FILE.gz`. `zcat` / `zgrep -c` read it
   without unpacking.
