# Solution: disk space

```bash
# Overview first
df -h /srv/data
du -h --max-depth=1 /srv/data | sort -rh

# 1. top 5 files, full path, largest first
find /srv/data -type f -printf '%s %p\n' | sort -rn | head -5 | cut -d' ' -f2- \
    > ~/answers/03-top5.txt
cat ~/answers/03-top5.txt

#    alternative with du (block based, same result here):
#    find /srv/data -type f -exec du -a {} + | sort -rn | head -5 | cut -f2-

# 2. biggest direct subdirectory
du -s /srv/data/*/ | sort -rn | head -1
du -s /srv/data/*/ | sort -rn | head -1 | cut -f2 | sed 's:/$::' > ~/answers/03-bigdir.txt

# 3. files > 10 MB
find /srv/data -type f -size +10M | wc -l > ~/answers/03-count.txt

# 4. total size of .log files in MiB
find /srv/data -type f -name '*.log' -printf '%s\n' \
    | awk '{s+=$1} END {print int(s/1024/1024)}' > ~/answers/03-logs-mb.txt
#    or: du -cm $(find /srv/data -name '*.log') | tail -1   (rounds up, careful)

# 5. old .tmp files: preview, then delete
find /srv/data -type f -name '*.tmp' -mtime +7 -ls
find /srv/data -type f -name '*.tmp' -mtime +7 -delete

# 6. empty directories
find /srv/data/cache -mindepth 1 -type d -empty -print -delete
```
