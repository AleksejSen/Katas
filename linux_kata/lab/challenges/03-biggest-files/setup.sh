#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

D=/srv/data
rm -rf "$D"
mkdir -p "$D"/{backups/db,backups/old,media/videos,media/images,logs/app,logs/nginx,cache/thumbs,cache/sessions,home/projects,home/.trash}

mk() { # mk <size-in-KiB> <path>: real blocks, so du agrees with ls
    mkdir -p "$(dirname "$2")"
    head -c "$(( $1 * 1024 ))" /dev/zero > "$2"
}

# Big ones (sizes in KiB). Ranking is designed to have no ties.
mk 61440 "$D/backups/db/prod-dump-2024-01.sql"
mk 47104 "$D/media/videos/team offsite.mp4"
mk 39936 "$D/home/.trash/.old-vm-image.qcow2"
mk 30720 "$D/backups/old/site-backup.tar"
mk 25600 "$D/logs/app/application.log"
mk 15360 "$D/media/videos/intro.mp4"
mk 12288 "$D/logs/nginx/access.log"
mk 9216  "$D/home/projects/dataset.csv"
mk 8192  "$D/backups/db/prod-dump-2023-12.sql.gz"
mk 6144  "$D/logs/app/application.log.1"
mk 3072  "$D/logs/nginx/error.log"

# Lots of small noise
for i in $(seq 1 40); do mk $((RANDOM % 900 + 10)) "$D/media/images/IMG_$((1000+i)).jpg"; done
for i in $(seq 1 25); do mk $((RANDOM % 50 + 1)) "$D/home/projects/src/file$i.py"; done
for i in $(seq 1 15); do mk $((RANDOM % 100 + 1)) "$D/logs/app/debug-$i.log"; done

# .tmp files: old ones must go, new ones must stay
for i in $(seq 1 6); do
    mk 512 "$D/cache/sessions/sess_old_$i.tmp"
    touch -d "$((8 + i)) days ago" "$D/cache/sessions/sess_old_$i.tmp"
done
mk 512 "$D/home/projects/build_old.tmp"; touch -d "30 days ago" "$D/home/projects/build_old.tmp"
for i in $(seq 1 4); do
    mk 256 "$D/cache/sessions/sess_new_$i.tmp"
    touch -d "$i days ago" "$D/cache/sessions/sess_new_$i.tmp"
done

# Empty directories in cache (and one non-empty one that must stay)
mkdir -p "$D"/cache/thumbs/{2023,2024}/{01,02,03} "$D/cache/empty-a" "$D/cache/empty b"
mk 4 "$D/cache/thumbs/2024/03/thumb1.jpg"

chown -R student:student "$D"

# Expected answers, computed from what's on disk
find "$D" -type f -printf '%s %p\n' | sort -rn | head -5 | cut -d' ' -f2- > "$STATE/top5"
du -s "$D"/*/ | sort -rn | head -1 | cut -f2 | sed 's:/$::' > "$STATE/bigdir"
find "$D" -type f -size +10M | wc -l > "$STATE/count"
find "$D" -type f -name '*.log' -printf '%s\n' | awk '{s+=$1} END {print int(s/1048576)}' > "$STATE/logsmb"
find "$D" -name '*.tmp' -mtime +7 > "$STATE/oldtmp"
find "$D" -name '*.tmp' -mtime -7 > "$STATE/newtmp"

answers_dir
