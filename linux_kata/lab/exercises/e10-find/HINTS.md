# Hints: find

Start each answer with `find project ...` and end with `| sort > ~/answers/e10/qN`.

1. `-name '*.log'` (quotes!)
2. `-iname 'readme*'`
3. `-type d -name cache`
4. `-size +1M`
5. `-type f -mtime +30`
6. `-type f -mtime -2`. Without `-type f` you also get directories.
7. `-empty`
8. `-type f -perm -o+w`
9. `-not -user student`
10. `-name '*.bak' -delete`. Run it without `-delete` first.
11. `-printf '%s\n'` prints the size of each file. Sum it with awk or
    `paste -sd+ | bc`.
12. `-exec chmod +x {} +`
13. `-xtype l`
14. `find project -name '*.conf' -exec grep -l SECRET {} +`
15. `-type f -printf '%s %p\n' | sort -rn | head -n 3`
16. `-maxdepth 1 -type f`. `-maxdepth` goes right after the path.
17. `find project -path project/vendor -prune -o -name '*.py' -print`.
    Without the final `-print`, the pruned directory is printed too.
18. `-perm -4000` (or `-perm -u+s`).
