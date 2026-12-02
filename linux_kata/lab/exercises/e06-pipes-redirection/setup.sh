#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

fresh_dirs
cd "$P"

cat > noisy.sh <<'EOF'
#!/usr/bin/env bash
# 120 lines on stdout, 37 on stderr, interleaved
for i in $(seq 1 120); do
    echo "out $i"
    if (( i % 3 == 1 && i <= 109 )); then echo "err $(( (i + 2) / 3 ))" >&2; fi
done
EOF
cat > report.sh <<'EOF'
#!/usr/bin/env bash
echo "=== disk report for cloud-vm-01 ==="
echo "root fs: 61% used"
echo "var fs:  83% used  <-- check"
echo "=== end ==="
EOF
chmod 755 noisy.sh report.sh
echo "# old reports" > all-reports.log

printf '%s\n' '# kata e06 config' 'mode=test' > /etc/kata-e06.conf
chmod 644 /etc/kata-e06.conf

mkdir junk
for f in "a.tmp" "b.tmp" "old report.txt" "draft 2.doc" "keep.me" "keep this.txt" "c.tmp"; do
    echo x > "junk/$f"
done
printf '%s\n' "junk/a.tmp" "junk/old report.txt" "junk/b.tmp" "junk/draft 2.doc" "junk/c.tmp" > cleanup.list

mkdir dirA dirB
touch dirA/{alpha,beta,gamma,delta,config.yml} dirB/{alpha,gamma,delta,epsilon,config.yaml}

printf '%s\n' mia leo anna tom sara erik > staff-hr.txt
printf '%s\n' tom ivan sara jonas mia     > staff-it.txt

mkdir src saved
for f in main.c util.c util.h Makefile notes.txt; do echo "$f" > src/$f; done
printf '%s\n' src/main.c src/util.c src/util.h > backup.list

give_to_student
