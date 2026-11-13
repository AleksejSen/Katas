# Hints: disk space

1. `find DIR -type f -printf '%s %p\n'` prints size in bytes and path.
   Pipe it into `sort -rn | head -5`, then remove the size column
   (`cut -d' ' -f2-` keeps everything after the first space, spaces in names included).
2. `du -sh /srv/data/*` gives one total per entry. `sort -h` understands `K M G`.
   Hidden directories need `/srv/data/.*` or `du -h --max-depth=1 /srv/data`.
3. `find -size +10M` and `wc -l`.
4. Add the sizes with `awk '{s+=$1} END {print s}'`. 1 MiB = 1048576 bytes.
   Or use `du -cb ... | tail -1`.
5. `find -mtime +7` = modified more than 7 days ago. Run it **without**
   `-delete` first to see what would go.
6. `find DIR -type d -empty`. `-delete` handles nested empty directories
   because it works depth-first.
