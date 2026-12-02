# Solution: sed

```bash
cd ~/practice/e08
A=~/answers/e08

sed 's/localhost/db.internal/g' app.conf             > $A/q1
sed -n '5,10p' lines.txt                             > $A/q2
sed '1,3d' report.csv                                > $A/q3
sed -e '/^\s*#/d' -e '/^\s*$/d' app.conf             > $A/q4

sed -i.bak 's/^port = 8080/port = 9090/' site.conf   # 5
sed -i 's/^debug = true/# &/' site.conf              # 6
sed -i '/^\[limits\]/a max_conn = 100' site.conf     # 7

sed -E 's/^([^,]+), (.+)$/\2 \1/' names.txt          > $A/q8
sed 's|/var/www/old|/srv/www/new|g' paths.txt        > $A/q9

sed -i 's/\r$//' dos.sh                              # 10
./dos.sh

sed -n '/-----BEGIN CERTIFICATE-----/,/-----END CERTIFICATE-----/p' cert.txt > $A/q11
sed 's/,/;/2' data.csv                               > $A/q12
sed -E 's/^([a-z_]+)=/\U\1\E=/' env.txt              > $A/q13
sed -i 's|http://|https://|g' site/*.html            # 14

cat > cleanup.sed <<'EOF'
/^\s*#/d
/^\s*$/d
s/localhost/db.internal/g
EOF
sed -f cleanup.sed app.conf                          > $A/q15
find deploy -name '*.conf' -exec sed -i 's/^version=1$/version=2/' {} +   # 16
```
