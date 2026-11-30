# Learn: archives and compression

Two separate ideas:

- **Archiving** packs many files and directories, with their permissions,
  owners and timestamps, into **one** file. `tar` does that, and does not
  compress.
- **Compression** makes one file smaller: `gzip`, `bzip2`, `xz`, `zstd`.

`.tar.gz` = tar first, then gzip. `zip` does both at once (and is what
Windows users send you).

---

## 1. tar: the three main modes

| Mode | Letter | Example |
|------|--------|---------|
| **c**reate | `c` | `tar -cf backup.tar dir/` |
| lis**t** | `t` | `tar -tf backup.tar` |
| e**x**tract | `x` | `tar -xf backup.tar` |

Modifiers:

| Flag | Meaning |
|------|---------|
| `-f FILE` | the archive file (always needed, put it last in the group: `-czf name`) |
| `-v` | verbose: list files as they are processed |
| `-z` | gzip (`.tar.gz`, `.tgz`) |
| `-j` | bzip2 (`.tar.bz2`) |
| `-J` | xz (`.tar.xz`) |
| `--zstd` | zstd (`.tar.zst`) |
| `-a` | pick the compression from the file name (with `c`) |
| `-C DIR` | change to DIR first (extract into DIR, or archive relative to DIR) |
| `-p` | keep permissions on extract (default for root) |
| `-O` | extract to stdout instead of files |
| `-r` | append files (uncompressed archives only) |
| `-u` | append files newer than the copy in the archive |
| `--exclude=PATTERN` | skip matching files/directories |
| `-T list` | archive the files named in `list` |

When **extracting**, modern GNU tar detects the compression itself, so
`tar -xf x.tar.xz` works without `-J`.

### Create

```bash
tar -cf project.tar project/                 # plain archive
tar -czf project.tar.gz project/             # gzip
tar -cjf project.tar.bz2 project/            # bzip2
tar -cJf project.tar.xz project/             # xz
tar -caf project.tar.zst project/            # by extension
tar -czf p.tgz --exclude='project/logs' --exclude='*.tmp' project/
tar -czf etc-$(date +%F).tar.gz -C / etc     # store "etc/..." (not "/etc/...")
tar -czvf backup.tgz dir/                    # show progress
```

`--exclude` patterns are matched against the **paths as stored**:
`project/logs` excludes the directory and its content. Put the options
before the directory names.

### List

```bash
tar -tf project.tar                    # names
tar -tvf project.tar.gz                # long listing: perms, owner, size, date
tar -tzf received.tar.gz | grep conf   # find something inside
```

### Extract

```bash
tar -xf backup.tar.gz                    # into the current directory
tar -xf backup.tar.gz -C /tmp/restore    # into another directory (must exist)
tar -xf backup.tar.gz etc/app/app.conf   # one file: use the path EXACTLY as listed
tar -xf backup.tar.gz etc/app            # one directory
tar -xf backup.tar.gz --wildcards '*.conf'   # by pattern
tar -xOf backup.tar.gz etc/app/version   # print a file to stdout, nothing written
tar -xf backup.tar.gz --strip-components=1   # drop the top directory level
```

⚠ Always **list before you extract** an archive from somewhere else. An
archive without a top-level directory (a "tarbomb") spills files into the
current directory, and an archive can contain absolute paths or `../`.

### Update

```bash
tar -rf project.tar extra.txt     # append (not possible on .tar.gz: decompress, append, recompress)
tar -uf project.tar project/      # append changed files
tar --delete -f project.tar project/tmp/x.tmp   # remove a member (uncompressed only)
```

### Verify and compare

```bash
tar -tzf backup.tar.gz >/dev/null && echo OK    # can it be read completely?
gzip -t backup.tar.gz && echo OK                # test the gzip layer only
tar -dzf backup.tar.gz                          # diff the archive against the disk
```

### Streaming: tar through pipes and ssh

```bash
tar -czf - dir/ | ssh host 'tar -xzf - -C /backup'   # copy a tree over ssh
ssh host 'tar -czf - /etc' > host-etc.tar.gz         # pull a remote backup
tar -cf - dir/ | (cd /dest && tar -xf -)              # copy a tree, keeping everything
tar -czf - dir/ | split -b 100M - backup.tgz.part     # split a big archive
```

`-` as the file name means stdout (create) or stdin (extract).

## 2. gzip, bzip2, xz, zstd

They compress **single files** and replace the original by default.

```bash
gzip big.log            # -> big.log.gz, big.log is gone
gzip -k big.log         # keep the original
gzip -9 big.log         # best compression (1 = fastest, 6 = default)
gunzip big.log.gz       # decompress (= gzip -d)
gzip -l big.log.gz      # compressed/uncompressed sizes and ratio
gzip -t file.gz         # test integrity
gzip -c f > f.gz        # write to stdout, keep the original

zcat old.log.gz         # print the decompressed content
zless old.log.gz        # page through it
zgrep ERROR old.log.gz  # grep inside (also: zgrep -c, -i ...)
zdiff a.gz b.gz

bzip2 / bunzip2 / bzcat / bzgrep      # .bz2
xz / unxz / xzcat / xzgrep            # .xz   (xz -T0 uses all cores)
zstd / unzstd / zstdcat               # .zst  (very fast, good ratio)
```

| Tool | Speed | Ratio | Typical use |
|------|-------|-------|-------------|
| gzip | fast | good | logs, everywhere, the default |
| bzip2 | slow | better | older archives |
| xz | slowest | best | software releases, long-term storage |
| zstd | very fast | very good | modern backups, packages |

Already compressed data (jpg, mp4, .gz) won't shrink further.

## 3. zip / unzip

```bash
zip archive.zip a.txt b.txt          # files
zip -r docs.zip docs/                # a directory: -r is REQUIRED, or you get an empty dir entry
zip -r site.zip site/ -x '*.tmp'     # exclude
zip -e secret.zip file               # password-protected (weak encryption)
zip -u archive.zip new.txt           # add/update

unzip -l archive.zip                 # list with sizes and dates
unzip -Z1 archive.zip                # names only (= zipinfo -1)
unzip archive.zip                    # extract here
unzip archive.zip -d out/            # into a directory (created if needed)
unzip archive.zip '*.csv' -d csv/    # only some files (quote the pattern)
unzip -o archive.zip                 # overwrite without asking
unzip -t archive.zip                 # test integrity
unzip -p archive.zip readme.txt      # print a member to stdout
```

## 4. Identifying archives

```bash
file mystery.bin           # "gzip compressed data", "XZ compressed data", "Zip archive"
tar -tf mystery.bin        # GNU tar autodetects compression when reading
```

## 5. Recipes

```bash
tar -czf /backup/home-$(date +%F).tar.gz -C /home alice     # dated backup
find /var/log -name '*.log' -mtime +7 -exec gzip {} +        # compress old logs
tar -tzf backup.tgz | head                                   # peek inside
tar -xzf backup.tgz -C / etc/nginx/nginx.conf                # restore one file in place
du -sh project/ project.tar*                                 # compare sizes
```

## Cheat sheet

**`tar`**

| Command | Does |
|---|---|
| `tar -cf a.tar dir` | create |
| `tar -czf` / `-cjf` / `-cJf` | create gzip / bzip2 / xz |
| `--exclude='*.tmp'` | skip matches |
| `-C DIR` | change dir first |
| `tar -tf a.tar` / `-tvf` | list / list with details |
| `tar -xf a.tar [-C DIR]` | extract (compression auto-detected) |
| `tar -xf a.tar member` | extract one member |
| `--wildcards '*.x'` | extract by pattern |
| `tar -xOf a.tar member` | print member to stdout |
| `tar -rf a.tar file` | append (uncompressed only) |
| `tar -czf - dir \| ssh h 'tar -xzf - -C /x'` | copy dir over ssh |

**Compression**

| Command | Does |
|---|---|
| `gzip f` / `gunzip f.gz` | compress / decompress |
| `gzip -k` | keep original |
| `gzip -9` | best compression |
| `gzip -l` / `-t` | ratio / test |
| `gzip -c f > f.gz` | to stdout |
| `zcat` `zgrep` `zless` | read .gz without unpacking |
| `xz` / `unxz` / `xzcat` | xz equivalents |
| `bzip2`, `zstd` | other compressors |

**`zip`**

| Command | Does |
|---|---|
| `zip -r a.zip dir -x '*.tmp'` | create, excluding |
| `unzip -l a.zip` | list |
| `unzip -Z1 a.zip` | names only |
| `unzip a.zip -d DIR` | extract into DIR |
| `unzip -t a.zip` | test |
| `unzip -p a.zip file` | print file to stdout |
| `unzip a.zip 'pattern'` | extract matching |
