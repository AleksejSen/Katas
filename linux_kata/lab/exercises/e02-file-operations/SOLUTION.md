# Solution: file operations

```bash
cd ~/practice/e02

# 1
mkdir workspace
touch workspace/notes.txt workspace/log{1..5}.txt

# 2
mkdir photos
cp inbox/*.jpg photos/

# 3
mkdir backup
cp -a inbox/old_project backup/

# 4
mv inbox/notes.md inbox/meeting-notes.md

# 5
mkdir reports
mv inbox/report-*.txt reports/

# 6
rm -r inbox/tmp

# 7
rm -- inbox/-dangerous         # or: rm ./inbox/-dangerous
# (here the path starts with "inbox/", so even plain `rm inbox/-dangerous` works.
#  From inside inbox/ you would need `rm -- -dangerous` or `rm ./-dangerous`.)

# 8
mv "inbox/my file with spaces.txt" inbox/my_file.txt

# 9
echo 'echo Hello' > script.sh
chmod 700 script.sh            # or: chmod u=rwx,go= script.sh
./script.sh

# 10
ln original.txt hard.txt
ln -s original.txt soft.txt
ls -li original.txt hard.txt soft.txt   # same inode for original and hard

# 11
printf 'Hello\nWorld\n' > greeting.txt
echo '!' >> greeting.txt

# 12
file /dev/null > ~/answers/e02/q12     # /dev/null: character special (1/3)

# 13
stat -c %h original.txt > ~/answers/e02/q13   # 2

# 14-16
cd batch
for f in *.txt; do mv -- "$f" "${f%.txt}.bak"; done      # change extension
for f in *\ *;  do mv -- "$f" "${f// /_}"; done          # spaces -> underscores
for f in IMG_*; do mv -- "$f" "photo_${f#IMG_}"; done    # change prefix
cd ..
```
