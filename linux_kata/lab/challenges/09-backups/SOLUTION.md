# Solution: backups

```bash
# 1. backup with excludes; -C /srv makes paths start with website/
tar -czf /backup/website.tar.gz -C /srv --exclude='*.log' --exclude='website/cache' website
tar -tzf /backup/website.tar.gz | head
tar -tzf /backup/website.tar.gz | grep -E '\.log$|/cache' || echo "clean"

# 2. count regular files without extracting
R=/srv/incoming/release-2.4.1.tar.gz
tar -tzf $R | head
tar -tzf $R | grep -v '/$' | wc -l > ~/answers/09-count.txt
#    exact alternative: tar -tvzf $R | grep -c '^-'

# 3. read one member to stdout
tar -xzf $R -O release-2.4.1/config/app.conf
tar -xzf $R -O release-2.4.1/config/app.conf | grep '^version=' | cut -d= -f2 > ~/answers/09-version.txt

# 4. extract one member
mkdir -p /tmp/restore
tar -xzf $R -C /tmp/restore release-2.4.1/config/app.conf
find /tmp/restore

# 5. mirror (dry run first, then for real)
rsync -av --delete --dry-run /srv/website/ /backup/mirror/
rsync -a --delete /srv/website/ /backup/mirror/

# 6. compress + search the compressed file
gzip /srv/website/logs/access.log
ls -lh /srv/website/logs/
zgrep -c POST /srv/website/logs/access.log.gz > ~/answers/09-posts.txt
#    or: zcat /srv/website/logs/access.log.gz | grep -c POST
```

The check compares the mirror with the source, ignoring the access log,
because task 6 changes it after the sync. If you did 6 before 5, that's fine.
