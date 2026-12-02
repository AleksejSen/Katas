# Hints: sed

1. `s/old/new/g`. The `g` matters.
2. `sed -n '5,10p'`. Without `-n` every line is printed, and lines 5-10 twice.
3. `sed '1,3d'`
4. Two deletes: `/^\s*#/d` and `/^\s*$/d`.
5. `sed -i.bak 's/^port = 8080/port = 9090/' site.conf`
6. `&` in the replacement stands for the matched text: `s/^debug = true/# &/`.
7. The `a` command with an address: `/^\[limits\]/a ...`. Escape `[` and `]`:
   in a regex they make a character class.
8. `sed -E 's/^([^,]+), (.+)$/\2 \1/'`. `[^,]+` = everything up to the comma.
9. `s|/var/www/old|/srv/www/new|g`
10. `\r` before the end of the line: `s/\r$//`. Check with `cat -A dos.sh`.
11. A range of two regexes, with `-n` and `p`.
12. A number flag: `s/,/;/2`.
13. GNU sed: `\U` upper-cases what follows, `\E` stops it.
    `sed -E 's/^([a-z_]+)=/\U\1\E=/'`.
14. `sed -i 's|http://|https://|g' site/*.html`
15. One sed command per line in the file, exactly as you would write it
    between the quotes: `/^\s*#/d` and so on. Then `sed -f cleanup.sed app.conf`.
16. `find deploy -name '*.conf' -exec sed -i 's/.../.../' {} +`. Run it
    without `-i` first to see what would change.
