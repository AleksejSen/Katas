#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

fresh_dirs
cd $P
for s in what compare kind checkpw countdown fizzbuzz sizes hosts retry stats sync ask; do
    printf '#!/usr/bin/env bash\n' > $s.sh
    chmod 755 $s.sh
done

# for sizes.sh
mkdir -p data/subdir
printf 'hello\n' > data/a.txt
printf '%0100d' 0 > "data/my report.csv"
: > data/empty.log
ln -s a.txt data/link-to-a

# for hosts.sh (last line without a newline on purpose)
printf '# inventory\nweb01 80\n\ndb01 5432\n  # indented comment\nbastion\ncache01 6379\nEND\nnever01 1\nnever02' > hosts.txt

# for retry.sh: fails until it has been called N times (N = $1)
cat > flaky.sh <<'SH'
#!/usr/bin/env bash
# flaky.sh N: fails the first N-1 times, then succeeds. Counter in ./.flaky
n=$(( $(cat .flaky 2>/dev/null || echo 0) + 1 ))
echo "$n" > .flaky
(( n >= $1 ))
SH
chmod 755 flaky.sh
give_to_student
